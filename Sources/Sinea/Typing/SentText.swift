import Foundation

nonisolated struct SentText: Codable {
    let startedAt: Date?
    let confirmedAt: Date
    let insertedAt: Date
    let original: String
    let inserted: String
    let tracedWords: Int
    let corrections: Int
}
