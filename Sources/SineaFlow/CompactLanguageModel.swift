import Foundation

public final class CompactLanguageModel: @unchecked Sendable {
    public typealias WordID = Int32

    public enum LoadingError: Error {
        case unreadable
        case malformed
    }

    static let unknown: WordID = 1
    static let boundary: WordID = 2
    static let firstWord: WordID = 3
    static let order = 4
    private static let magic = Data("GLM1".utf8)
    private static let backoff = log(Float(0.4))
    private static let unknownPenalty: Float = -20
    private static let addedWordRarity: Float = 0.6

    let words: [String]
    public let identifiers: [String: WordID]
    private let baseCount: Int
    private let addedScore: Float
    private let storage: NSData
    private let bytes: UnsafeRawPointer
    private let bits: UInt64
    private let ending: Float
    private let unigramOffset: Int
    private let tables: [Table]

    private struct Table {
        let keys: Int
        let scores: Int
        let count: Int
    }

    public convenience init(contentsOf url: URL) throws {
        guard let storage = try? NSData(contentsOf: url, options: .alwaysMapped) else { throw LoadingError.unreadable }
        try self.init(storage: storage)
    }

    convenience init(data: Data) throws {
        try self.init(storage: NSData(data: data))
    }

    private init(storage: NSData) throws {
        self.storage = storage
        bytes = storage.bytes
        var cursor = Cursor(bytes: bytes, count: storage.length)
        guard try cursor.take(Self.magic.count) == Self.magic else { throw LoadingError.malformed }
        bits = UInt64(try cursor.read(UInt32.self))
        let count = Int(try cursor.read(UInt32.self))
        ending = try cursor.read(Float.self)
        let size = Int(try cursor.read(UInt32.self))
        guard let text = String(data: try cursor.take(size), encoding: .utf8) else { throw LoadingError.malformed }
        words = text.components(separatedBy: "\n")
        guard words.count == count else { throw LoadingError.malformed }
        identifiers = Dictionary(words.enumerated().map { ($1, WordID($0) + Self.firstWord) }, uniquingKeysWith: { first, _ in first })
        baseCount = count
        addedScore = Self.unknownPenalty
        unigramOffset = try cursor.skip(MemoryLayout<Float>.size * count)
        tables = try (2...Self.order).map { _ in
            let count = Int(try cursor.read(UInt64.self))
            let keys = try cursor.skip(MemoryLayout<UInt64>.size * count)
            let scores = try cursor.skip(MemoryLayout<Float16>.size * count)
            return Table(keys: keys, scores: scores, count: count)
        }
    }

    private init(base: CompactLanguageModel, adding added: [String], scored score: Float) {
        words = base.words + added
        var identifiers = base.identifiers
        for (offset, word) in added.enumerated() {
            identifiers[word] = WordID(base.words.count + offset) + Self.firstWord
        }
        self.identifiers = identifiers
        baseCount = base.baseCount
        addedScore = score
        storage = base.storage
        bytes = base.bytes
        bits = base.bits
        ending = base.ending
        unigramOffset = base.unigramOffset
        tables = base.tables
    }

    public func adding(_ vocabulary: some Sequence<String>) -> CompactLanguageModel {
        let added = Set(vocabulary.map { $0.lowercased() }).filter { !$0.isEmpty && identifiers[$0] == nil }.sorted()
        guard !added.isEmpty else { return self }
        let unigrams = (0..<baseCount).map { unigram(WordID($0) + Self.firstWord) }.sorted(by: >)
        let rank = min(Int(Float(unigrams.count) * Self.addedWordRarity), unigrams.count - 1)
        return CompactLanguageModel(base: self, adding: added, scored: unigrams.isEmpty ? Self.unknownPenalty : unigrams[rank])
    }

    func identifier(of word: String) -> WordID {
        identifiers[word] ?? Self.unknown
    }

    func word(for identifier: WordID) -> String? {
        let index = Int(identifier - Self.firstWord)
        return words.indices.contains(index) ? words[index] : nil
    }

    func unigram(_ word: WordID) -> Float {
        let index = Int(word - Self.firstWord)
        guard words.indices.contains(index) else { return Self.unknownPenalty }
        if index >= baseCount { return addedScore }
        return bytes.loadUnaligned(fromByteOffset: unigramOffset + MemoryLayout<Float>.size * index, as: Float.self)
    }

    func score(_ word: WordID, after context: some Collection<WordID>) -> Float {
        if isAdded(word) { return Self.backoff + unigram(word) }
        var penalty: Float = 0
        for order in stride(from: min(Self.order, context.count + 1), through: 2, by: -1) {
            let history = context.suffix(order - 1).reduce(UInt64(0)) { ($0 << bits) | UInt64(isAdded($1) ? Self.unknown : $1) }
            let table = tables[order - 2]
            let key = (history << bits) | UInt64(word)
            let index = lowerBound(key, in: table)
            if index < table.count, self.key(at: index, in: table) == key {
                return penalty + score(at: index, in: table)
            }
            let start = lowerBound(history << bits, in: table)
            if start < table.count, self.key(at: start, in: table) >> bits == history {
                penalty += Self.backoff
            }
        }
        switch word {
        case Self.boundary: return penalty + ending
        case Self.unknown: return penalty + Self.unknownPenalty
        default: return penalty + unigram(word)
        }
    }

    private func isAdded(_ word: WordID) -> Bool {
        Int(word - Self.firstWord) >= baseCount
    }

    private func key(at index: Int, in table: Table) -> UInt64 {
        bytes.loadUnaligned(fromByteOffset: table.keys + MemoryLayout<UInt64>.size * index, as: UInt64.self)
    }

    private func score(at index: Int, in table: Table) -> Float {
        Float(bytes.loadUnaligned(fromByteOffset: table.scores + MemoryLayout<Float16>.size * index, as: Float16.self))
    }

    private func lowerBound(_ key: UInt64, in table: Table) -> Int {
        var low = 0
        var high = table.count
        while low < high {
            let middle = (low + high) / 2
            if self.key(at: middle, in: table) < key { low = middle + 1 } else { high = middle }
        }
        return low
    }
}

private struct Cursor {
    let bytes: UnsafeRawPointer
    let count: Int
    var offset = 0

    mutating func skip(_ length: Int) throws -> Int {
        guard length >= 0, offset + length <= count else { throw CompactLanguageModel.LoadingError.malformed }
        defer { offset += length }
        return offset
    }

    mutating func take(_ length: Int) throws -> Data {
        Data(bytes: bytes + (try skip(length)), count: length)
    }

    mutating func read<Value: BitwiseCopyable>(_ type: Value.Type) throws -> Value {
        bytes.loadUnaligned(fromByteOffset: try skip(MemoryLayout<Value>.size), as: Value.self)
    }
}
