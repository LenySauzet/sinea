import Foundation
import Observation

@Observable
final class HistoryStore {
    private static let key = "history"
    private static let limit = 20

    private(set) var entries: [String]
    @ObservationIgnored private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        entries = defaults.stringArray(forKey: Self.key) ?? []
    }

    func record(_ text: String) {
        entries.removeAll { $0 == text }
        entries.insert(text, at: 0)
        entries = Array(entries.prefix(Self.limit))
        defaults.set(entries, forKey: Self.key)
    }

    func clear() {
        entries = []
        defaults.removeObject(forKey: Self.key)
    }
}
