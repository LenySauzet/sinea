import Foundation
import SineaCore
import Testing

@testable import Sinea

final class DataStoreTests {
    let directory = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString, directoryHint: .isDirectory)
    let personal: PersonalStore
    let journals: [Journal]
    let history = HistoryStore(defaults: MemoryDefaults())
    let activity: ActivityStore
    let stats: StatsStore
    let data: DataStore

    init() {
        let directory = directory
        personal = PersonalStore(directory: directory)
        journals = ["traces", "flows", "sends", "phrases"].map { Journal(name: $0, directory: directory) }
        activity = ActivityStore(directory: directory)
        stats = StatsStore(activity: activity, defaults: MemoryDefaults())
        data = DataStore(directory: directory, personal: personal, journals: journals, history: history, stats: stats, activity: activity)
    }

    deinit {
        try? FileManager.default.removeItem(at: directory)
    }

    private func fill() async {
        await personal.load()
        await activity.load()
        personal.learn(from: "bonjour bonjour")
        journals.forEach { $0.write(["word": "bonjour"]) }
        history.record("Bonjour")
        stats.noteTracedWord()
        flush()
    }

    private func flush() {
        personal.flush()
        activity.flush()
        journals.forEach { $0.flush() }
    }

    @Test func everyCategoryStartsEmpty() {
        #expect(DataCategory.allCases.allSatisfy { !data.hasData(in: $0) })
    }

    @Test func erasingOneCategoryKeepsTheOthers() async {
        await fill()
        #expect(DataCategory.allCases.allSatisfy { data.hasData(in: $0) })
        #expect(await data.bytes(in: .recordings) > 0)
        data.erase([.recordings])
        flush()
        #expect(!data.hasData(in: .recordings))
        #expect(data.hasData(in: .learning) && data.hasData(in: .history) && data.hasData(in: .statistics))
    }

    @Test func erasingEverythingLeavesNoFileBehind() async throws {
        await fill()
        data.erase(Set(DataCategory.allCases))
        flush()
        #expect(DataCategory.allCases.allSatisfy { !data.hasData(in: $0) })
        #expect(personal.familiarWords.isEmpty)
        #expect(stats.stats == TypingStats())
        let left = try FileManager.default.contentsOfDirectory(atPath: directory.path)
        #expect(left.isEmpty)
    }
}
