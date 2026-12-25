import Foundation

nonisolated struct SentText: Codable, Hashable, Sendable {
    let startedAt: Date?
    let confirmedAt: Date
    let insertedAt: Date
    let original: String
    let inserted: String
    let tracedWords: Int
    let corrections: Int

    var isEdited: Bool {
        original.trimmingCharacters(in: .whitespacesAndNewlines) != inserted.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    func matches(_ query: String) -> Bool {
        inserted.localizedStandardContains(query) || (isEdited && original.localizedStandardContains(query))
    }
}
