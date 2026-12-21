import Foundation

public enum RevisionCheck {
    private static let respellingPrefix = 4
    private static let substantialLength = 4
    private static let toleratedSmallInventions = 2

    public static func invents(_ revised: String, from original: String, readings: [SwipedWord] = []) -> Bool {
        let sources = words(in: original)
        let allowed = Set(sources + readings.flatMap { $0.readings.flatMap(words) })
        let invented = words(in: revised).filter { word in
            !allowed.contains(word) && !sources.contains { isRespelling(word, of: $0) }
        }
        return invented.contains { $0.count >= substantialLength } || invented.count > toleratedSmallInventions
    }

    private static func words(in text: String) -> [String] {
        text.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
            .replacingOccurrences(of: "’", with: "'")
            .split { !$0.isLetter && $0 != "'" }
            .map(String.init)
    }

    private static func isRespelling(_ word: String, of source: String) -> Bool {
        let shared = zip(word, source).prefix { $0 == $1 }.count
        if shared >= respellingPrefix { return true }
        return Array(word).editDistance(to: Array(source)) <= max(1, min(word.count, source.count) / 3)
    }
}
