import Foundation

enum DictionaryList {
    static func yourWords(_ words: [String], dates: [String: Date], counts: [String: Int]) -> [DictionaryEntry] {
        words.map { DictionaryEntry(word: $0, uses: counts[$0.lowercased()] ?? 0, added: dates[$0]) }
    }

    static func learned(_ familiar: Set<String>, counts: [String: Int], excluding yours: [String]) -> [DictionaryEntry] {
        let taken = Set(yours.map { $0.lowercased() })
        return familiar.filter { !taken.contains($0.lowercased()) }.map { DictionaryEntry(word: $0, uses: counts[$0] ?? 0) }
    }

    static func arranged(_ entries: [DictionaryEntry], matching query: String, by order: WordOrder) -> [DictionaryEntry] {
        let query = query.trimmingCharacters(in: .whitespaces)
        let matching = query.isEmpty ? entries : entries.filter { $0.word.localizedStandardContains(query) }
        return matching.sorted { lhs, rhs in
            switch order {
            case .uses where lhs.uses != rhs.uses: return lhs.uses > rhs.uses
            case .added where lhs.added != rhs.added: return (lhs.added ?? .distantPast) > (rhs.added ?? .distantPast)
            default: return lhs.word.localizedCaseInsensitiveCompare(rhs.word) == .orderedAscending
            }
        }
    }

    static func problem(adding word: String, to words: [String]) -> String? {
        let word = word.trimmingCharacters(in: .whitespacesAndNewlines)
        return words.contains { $0.caseInsensitiveCompare(word) == .orderedSame } ? "Already in your dictionary" : nil
    }

    static func importedWords(from text: String) -> [String] {
        var seen = Set<String>()
        return text.split(whereSeparator: \.isNewline)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty && seen.insert($0.lowercased()).inserted }
    }

    static func exported(_ words: [String]) -> String {
        words.joined(separator: "\n") + (words.isEmpty ? "" : "\n")
    }
}
