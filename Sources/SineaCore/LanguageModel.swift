import Foundation

public struct LanguageModel: Sendable {
    struct Context: Hashable, Sendable {
        fileprivate let older: Int32
        fileprivate let newer: Int32

        static let sentenceStart = Context(older: LanguageModel.boundary, newer: LanguageModel.boundary)
    }

    private static let boundary: Int32 = 0
    private static let unknown: Int32 = 1
    private static let idBits: UInt64 = 21
    private static let backoff = log(Float(0.4))

    private let vocabulary: [String: Int32]
    private let unigrams: [Float]
    private let contextCounts: [UInt32]
    private let pairContextCounts: [UInt64: UInt32]
    private let bigrams: [UInt64: UInt32]
    private let trigrams: [UInt64: UInt32]

    public init(lexicon: Lexicon, sentences: some Sequence<String>) {
        var vocabulary: [String: Int32] = [:]
        var weights: [Float] = [0, 0]
        for entry in lexicon.entries where vocabulary[entry.word] == nil {
            vocabulary[entry.word] = Int32(weights.count)
            weights.append(exp(entry.logFrequency))
        }
        let total = weights.reduce(0, +)
        let floor = log(weights.filter { $0 > 0 }.min() ?? 1) - log(total)
        unigrams = weights.enumerated().map { id, weight in
            id == Int(Self.unknown) || weight == 0 ? floor : log(weight / total)
        }

        var contextCounts = [UInt32](repeating: 0, count: weights.count)
        var pairContextCounts: [UInt64: UInt32] = [:]
        var bigrams: [UInt64: UInt32] = [:]
        var trigrams: [UInt64: UInt32] = [:]
        for sentence in sentences {
            var older = Self.boundary
            var newer = Self.boundary
            for token in Self.tokens(in: sentence) {
                let id = vocabulary[token] ?? Self.unknown
                contextCounts[Int(newer)] += 1
                pairContextCounts[Self.key(older, newer), default: 0] += 1
                bigrams[Self.key(newer, id), default: 0] += 1
                trigrams[Self.key(older, newer, id), default: 0] += 1
                older = newer
                newer = id
            }
        }
        self.vocabulary = vocabulary
        self.contextCounts = contextCounts
        self.pairContextCounts = pairContextCounts
        self.bigrams = bigrams
        self.trigrams = trigrams
    }

    public static func tokens(in sentence: String) -> [String] {
        sentence.lowercased()
            .replacingOccurrences(of: "’", with: "'")
            .matches(of: /\p{L}+(?:'\p{L}+)*/)
            .map { String($0.output) }
    }

    func extending(_ context: Context, with word: String) -> Context {
        Context(older: context.newer, newer: id(of: word))
    }

    func logProbability(of word: String, after context: Context) -> Float {
        let word = id(of: word)
        let pairCount = pairContextCounts[Self.key(context.older, context.newer)] ?? 0
        if pairCount > 0, let count = trigrams[Self.key(context.older, context.newer, word)] {
            return log(Float(count) / Float(pairCount))
        }
        let contextCount = contextCounts[Int(context.newer)]
        if contextCount > 0, let count = bigrams[Self.key(context.newer, word)] {
            return Self.backoff + log(Float(count) / Float(contextCount))
        }
        return 2 * Self.backoff + unigrams[Int(word)]
    }

    private func id(of word: String) -> Int32 {
        vocabulary[word] ?? Self.unknown
    }

    private static func key(_ first: Int32, _ second: Int32) -> UInt64 {
        UInt64(first) << idBits | UInt64(second)
    }

    private static func key(_ first: Int32, _ second: Int32, _ third: Int32) -> UInt64 {
        UInt64(first) << (2 * idBits) | UInt64(second) << idBits | UInt64(third)
    }
}
