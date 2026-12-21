import Foundation

public struct Lexicon: Sendable {
    public struct Entry: Sendable, Equatable {
        public let word: String
        public let logFrequency: Float
    }

    private static let unfamiliarRank = 500
    private static let elisionHostLimit = 4000
    private static let elisionPenalty: Float = 0.7
    private static let elisionInitials: Set<Character> = ["a", "e", "i", "o", "u", "y", "h"]

    private static let restrictedElisions: [String: Set<String>] = [
        "c'": ["est", "était", "étaient", "étais", "en"]
    ]

    private static let pronounElisions: [String: Set<String>] = [
        "on": ["l'", "qu'", "lorsqu'", "puisqu'"],
        "il": ["s'", "qu'", "lorsqu'", "puisqu'", "jusqu'"],
        "ils": ["s'", "qu'", "lorsqu'", "puisqu'", "jusqu'"],
        "elle": ["d'", "qu'", "lorsqu'", "puisqu'", "jusqu'"],
        "elles": ["d'", "qu'", "lorsqu'", "puisqu'", "jusqu'"],
        "eux": ["d'"],
        "en": ["j'", "m'", "n'", "s'", "t'", "qu'", "jusqu'", "c'"],
        "y": ["j'", "m'", "n'", "s'", "t'", "qu'", "jusqu'"],
    ]

    private static let pluralVerbEndings = ["ez", "ons", "ent", "iez"]

    public let language: Language
    public let entries: [Entry]
    private let frequencies: [String: Float]

    public init(language: Language, frequencyList: String) {
        let parsed = frequencyList.split(whereSeparator: \.isNewline).enumerated().compactMap { rank, line -> Entry? in
            let fields = line.split(separator: " ")
            guard let word = fields.first else { return nil }
            let count = fields.count > 1 ? Float(fields[1]) : nil
            return Entry(word: String(word), logFrequency: log(count ?? 1_000_000 / Float(rank + 1)))
        }
        let top = parsed.map(\.logFrequency).max() ?? 0
        self.init(language: language, entries: parsed.map { Entry(word: $0.word, logFrequency: $0.logFrequency - top) })
    }

    private init(language: Language, entries: [Entry]) {
        self.language = language
        self.entries = entries
        frequencies = Dictionary(entries.map { ($0.word, $0.logFrequency) }, uniquingKeysWith: max)
    }

    public func contains(_ word: String) -> Bool {
        frequencies[word] != nil
    }

    func logFrequency(of word: String) -> Float? {
        frequencies[word]
    }

    var unfamiliarFrequency: Float {
        entries.isEmpty ? 0 : entries[min(Self.unfamiliarRank, entries.count - 1)].logFrequency
    }

    public func addingElisions() -> Lexicon {
        let elisions = entries.filter { language.elisions.contains($0.word) }
        guard let strongest = elisions.map(\.logFrequency).max() else { return self }
        let hosts = entries.lazy.filter { Self.acceptsElision($0.word) }.prefix(Self.elisionHostLimit)
        let additions = hosts.flatMap { host in
            elisions.compactMap { elision -> Entry? in
                let word = elision.word + host.word
                guard !contains(word), Self.elides(elision.word, before: host.word) else { return nil }
                return Entry(word: word, logFrequency: host.logFrequency + elision.logFrequency - strongest - Self.elisionPenalty)
            }
        }
        return Lexicon(language: language, entries: entries + additions)
    }

    public func adding(customWords: [String]) -> Lexicon {
        let frequency = unfamiliarFrequency
        let additions =
            customWords
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty && !contains($0) }
            .map { Entry(word: $0, logFrequency: frequency) }
        return Lexicon(language: language, entries: entries + additions)
    }

    static func acceptsElision(_ word: String) -> Bool {
        guard word.count > 1, !word.contains("'"), let first = word.gesturePath.first else { return false }
        return elisionInitials.contains(first)
    }

    private static func elides(_ elision: String, before host: String) -> Bool {
        if let hosts = restrictedElisions[elision] { return hosts.contains(host) }
        if elision == "j'", pronounElisions[host] == nil, pluralVerbEndings.contains(where: host.hasSuffix) { return false }
        if let elisions = pronounElisions[host] { return elisions.contains(elision) }
        return true
    }
}
