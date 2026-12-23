import Foundation

nonisolated struct InboxRecord: Codable, Equatable, Sendable {
    var read: Set<String> = []
    var firstSeen: [String: Date] = [:]
}
