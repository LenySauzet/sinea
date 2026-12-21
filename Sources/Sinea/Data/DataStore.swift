import Foundation
import SineaCore

final class DataStore {
    let directory: URL
    private let personal: PersonalStore
    private let journals: [Journal]
    private let history: HistoryStore
    private let stats: StatsStore
    private let activity: ActivityStore

    init(
        directory: URL = .sineaSupportDirectory, personal: PersonalStore, journals: [Journal], history: HistoryStore, stats: StatsStore,
        activity: ActivityStore
    ) {
        self.directory = directory
        self.personal = personal
        self.journals = journals
        self.history = history
        self.stats = stats
        self.activity = activity
    }

    func files(in category: DataCategory) -> [URL] {
        switch category {
        case .learning: personal.files
        case .recordings: journals.map(\.fileURL)
        case .history: []
        case .statistics: activity.files
        }
    }

    func hasData(in category: DataCategory) -> Bool {
        switch category {
        case .learning: !personal.model.isEmpty || exists(files(in: category))
        case .recordings: exists(files(in: category))
        case .history: !history.entries.isEmpty
        case .statistics: !stats.isEmpty
        }
    }

    func bytes(in category: DataCategory) async -> Int {
        await Self.size(of: files(in: category))
    }

    func erase(_ categories: Set<DataCategory>) {
        for category in categories {
            switch category {
            case .learning: personal.erase()
            case .recordings: journals.forEach { $0.erase() }
            case .history: history.clear()
            case .statistics: stats.reset()
            }
        }
    }

    private func exists(_ files: [URL]) -> Bool {
        files.contains { FileManager.default.fileExists(atPath: $0.path) }
    }

    @concurrent
    private nonisolated static func size(of files: [URL]) async -> Int {
        files.compactMap { try? $0.resourceValues(forKeys: [.fileSizeKey]).fileSize }.reduce(0, +)
    }
}
