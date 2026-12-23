import Foundation
import Observation

@Observable
final class SentHistory {
    nonisolated static let limit = 1_000

    private(set) var texts: [SentText] = []
    private(set) var isLoaded = false
    @ObservationIgnored private let journal: Journal

    init(journal: Journal) {
        self.journal = journal
    }

    func load() async {
        texts = await Self.newest(in: journal)
        isLoaded = true
    }

    func remove(_ text: SentText) {
        texts.removeAll { $0 == text }
        journal.remove(SentText.self) { $0 == text }
    }

    func restore(_ text: SentText) {
        journal.write(text)
        guard !texts.contains(text) else { return }
        texts.insert(text, at: texts.firstIndex { $0.insertedAt < text.insertedAt } ?? texts.endIndex)
    }

    @concurrent
    private nonisolated static func newest(in journal: Journal) async -> [SentText] {
        let records = await journal.records(of: SentText.self)
        return Array(records.sorted { $0.insertedAt > $1.insertedAt }.prefix(limit))
    }
}
