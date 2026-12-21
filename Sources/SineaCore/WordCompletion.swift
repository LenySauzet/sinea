import Foundation

public struct WordCompletion: Sendable, Equatable {
    public let word: String
    public let share: Float
}

extension Lexicon {
    public func completion(of prefix: String) -> WordCompletion? {
        let prefix = prefix.lowercased()
        guard !prefix.isEmpty else { return nil }
        var best: Entry?
        var total: Float = 0
        for entry in entries where entry.word.hasPrefix(prefix) && entry.word != prefix {
            total += exp(entry.logFrequency)
            if best.map({ entry.logFrequency > $0.logFrequency }) ?? true { best = entry }
        }
        guard let best, total > 0 else { return nil }
        let typedWeight = logFrequency(of: prefix).map(exp) ?? 0
        return WordCompletion(word: best.word, share: exp(best.logFrequency) / (total + typedWeight))
    }
}
