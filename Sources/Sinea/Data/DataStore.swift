import Foundation
import SineaCore

final class DataStore {
    let directory: URL
    private let personal: PersonalStore
    private let traces: Journal
    private let flows: Journal
    private let sends: Journal
    private let phrases: Journal
    private let history: HistoryStore
    private let stats: StatsStore
    private let activity: ActivityStore
    private let practice: PracticeStore

    init(
        directory: URL = .sineaSupportDirectory, personal: PersonalStore, traces: Journal, flows: Journal, sends: Journal,
        phrases: Journal, history: HistoryStore, stats: StatsStore, activity: ActivityStore, practice: PracticeStore
    ) {
        self.directory = directory
        self.personal = personal
        self.traces = traces
        self.flows = flows
        self.sends = sends
        self.phrases = phrases
        self.history = history
        self.stats = stats
        self.activity = activity
        self.practice = practice
    }

    var learnedWords: Int {
        personal.familiarWords.count
    }

    var recentTexts: Int {
        history.entries.count
    }

    func files(in category: DataCategory) -> [URL] {
        journals(in: category).map(\.fileURL) + stored(in: category)
    }

    func hasData(in category: DataCategory) -> Bool {
        switch category {
        case .learning: !personal.model.isEmpty || exists(files(in: category))
        case .traces, .sentTexts, .practice: exists(files(in: category))
        case .practiceProgress: !practice.log.isEmpty || exists(files(in: category))
        case .history: !history.entries.isEmpty
        case .statistics: !stats.isEmpty
        }
    }

    func bytes(in categories: Set<DataCategory>) async -> Int {
        await Self.size(of: categories.flatMap(files(in:)))
    }

    func practiceSentences() async -> Int {
        await phrases.text().split(whereSeparator: \.isNewline).count
    }

    func erase(_ categories: Set<DataCategory>) {
        for category in categories {
            switch category {
            case .traces, .sentTexts, .practice: journals(in: category).forEach { $0.erase() }
            case .learning: personal.erase()
            case .practiceProgress: practice.erase()
            case .history: history.clear()
            case .statistics: stats.reset()
            }
        }
    }

    func flush() {
        [traces, flows, sends, phrases].forEach { $0.flush() }
        personal.flush()
        activity.flush()
        practice.flush()
    }

    func export(to folder: URL) async throws {
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        for journal in [traces, flows, sends, phrases] {
            await journal.copy(to: folder.appending(path: journal.fileURL.lastPathComponent))
        }
        flush()
        try await Self.copy(stored(in: .learning) + stored(in: .statistics) + stored(in: .practiceProgress), into: folder)
    }

    private func journals(in category: DataCategory) -> [Journal] {
        switch category {
        case .traces: [traces, flows]
        case .sentTexts: [sends]
        case .practice: [phrases]
        case .learning, .practiceProgress, .history, .statistics: []
        }
    }

    private func stored(in category: DataCategory) -> [URL] {
        switch category {
        case .learning: personal.files
        case .statistics: activity.files
        case .practiceProgress: practice.files
        case .traces, .sentTexts, .practice, .history: []
        }
    }

    private func exists(_ files: [URL]) -> Bool {
        files.contains { FileManager.default.fileExists(atPath: $0.path) }
    }

    @concurrent
    private nonisolated static func size(of files: [URL]) async -> Int {
        files.compactMap { (try? FileManager.default.attributesOfItem(atPath: $0.path)[.size]) as? Int }.reduce(0, +)
    }

    @concurrent
    private nonisolated static func copy(_ files: [URL], into folder: URL) async throws {
        let manager = FileManager.default
        for file in files where manager.fileExists(atPath: file.path) {
            let destination = folder.appending(path: file.lastPathComponent)
            try? manager.removeItem(at: destination)
            try manager.copyItem(at: file, to: destination)
        }
    }
}
