import Foundation
import Synchronization

nonisolated final class Replies: Sendable {
    private let replies = Mutex<[String: PolarStub.Reply]>([:])

    func set(_ reply: PolarStub.Reply, for action: String) {
        replies.withLock { $0[action] = reply }
    }

    func reply(to sent: PolarStub.Sent) -> PolarStub.Reply {
        replies.withLock { $0[sent.path.components(separatedBy: "/").last ?? ""] } ?? .offline
    }
}
