import Foundation

nonisolated struct SentText: Codable, Hashable, Sendable {
    let startedAt: Date?
    let confirmedAt: Date
    let insertedAt: Date
    let original: String
    let inserted: String
    let tracedWords: Int
    let corrections: Int
}
