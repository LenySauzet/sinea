import Foundation

public struct PersonalModel: Sendable, Codable, Equatable {
    struct RememberedTrace: Sendable, Equatable {
        let word: String
        let samples: [Point]
    }

    static let traceSampleCount = 32
    private static let tracesPerWord = 3

    public private(set) var wordCounts: [String: Int] = [:]
    private var pairCounts: [String: Int] = [:]
    private var traces: [String: [[Point]]] = [:]

    public init() {}

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        wordCounts = try container.decodeIfPresent([String: Int].self, forKey: .wordCounts) ?? [:]
        pairCounts = try container.decodeIfPresent([String: Int].self, forKey: .pairCounts) ?? [:]
        traces = try container.decodeIfPresent([String: [[Point]]].self, forKey: .traces) ?? [:]
    }

    public mutating func learn(_ words: [String]) {
        var previous: String?
        for word in words.map({ $0.lowercased() }) {
            wordCounts[word, default: 0] += 1
            if let previous {
                pairCounts[Self.pair(previous, word), default: 0] += 1
            }
            previous = word
        }
    }

    public mutating func remember(_ trace: [Point], as word: String) {
        guard trace.count > 1, !word.isEmpty else { return }
        var remembered = traces[word, default: []]
        remembered.append(Polyline.resample(trace, count: Self.traceSampleCount))
        traces[word] = Array(remembered.suffix(Self.tracesPerWord))
    }

    public mutating func forget(_ word: String) {
        let word = word.lowercased()
        wordCounts[word] = nil
        pairCounts = pairCounts.filter { !$0.key.split(separator: " ").contains { $0 == word } }
        traces = traces.filter { $0.key.lowercased() != word }
    }

    var rememberedTraces: some Sequence<RememberedTrace> {
        traces.lazy.flatMap { word, samples in samples.lazy.map { RememberedTrace(word: word, samples: $0) } }
    }

    public var isEmpty: Bool {
        wordCounts.isEmpty && pairCounts.isEmpty && traces.isEmpty
    }

    public func words(usedAtLeast count: Int) -> Set<String> {
        Set(wordCounts.filter { $0.value >= count && $0.key.count > 1 && $0.key.allSatisfy(\.isLetter) }.keys)
    }

    func familiarity(of word: String) -> Float {
        log1p(Float(wordCounts[word.lowercased()] ?? 0))
    }

    func affinity(of word: String, after previous: String?) -> Float {
        guard let previous else { return 0 }
        return log1p(Float(pairCounts[Self.pair(previous.lowercased(), word.lowercased())] ?? 0))
    }

    public func followers(of word: String?, limit: Int) -> [String] {
        guard let word else { return [] }
        let prefix = word.lowercased() + " "
        return
            pairCounts
            .filter { $0.key.hasPrefix(prefix) && $0.value > 1 }
            .sorted { $0.value > $1.value || ($0.value == $1.value && $0.key < $1.key) }
            .prefix(limit)
            .map { String($0.key.dropFirst(prefix.count)) }
    }

    private static func pair(_ first: String, _ second: String) -> String {
        "\(first) \(second)"
    }
}
