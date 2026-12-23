import Foundation

nonisolated struct UpdateConfiguration: Equatable, Sendable {
    let feedURL: URL
    let publicKey: String

    init?(info: [String: Any]) {
        guard let feed = (info["SUFeedURL"] as? String)?.trimmingCharacters(in: .whitespaces),
            let url = URL(string: feed), url.scheme == "https", url.host() != nil,
            let key = (info["SUPublicEDKey"] as? String)?.trimmingCharacters(in: .whitespaces), !key.isEmpty
        else { return nil }
        feedURL = url
        publicKey = key
    }
}
