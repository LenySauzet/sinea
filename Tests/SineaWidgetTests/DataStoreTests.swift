import Foundation
import SineaCore
import Testing

@testable import Sinea

final class DataStoreTests {
    let directory = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString, directoryHint: .isDirectory)
    let personal: PersonalStore
    let traces: Journal
    let flows: Journal
    let sends: Journal
    let phrases: Journal
    let history = HistoryStore(defaults: MemoryDefaults())
    let activity: ActivityStore
    let stats: StatsStore
    let practice: PracticeStore
    let data: DataStore

    init() {
        let directory = directory
        personal = PersonalStore(directory: directory)
        traces = Journal(name: "traces", directory: directory)
        flows = Journal(name: "flows", directory: directory)
        sends = Journal(name: "sends", directory: directory)
        phrases = Journal(name: "phrases", directory: directory)
        activity = ActivityStore(directory: directory)
        stats = StatsStore(activity: activity, defaults: MemoryDefaults())
        practice = PracticeStore(directory: directory)
        data = DataStore(
            directory: directory, personal: personal, traces: traces, flows: flows, sends: sends, phrases: phrases, history: history,
            stats: stats, activity: activity, practice: practice)
    }

    deinit {
        try? FileManager.default.removeItem(at: directory)
    }

    private func fill() async {
        await personal.load()
        await activity.load()
        await practice.load()
        personal.learn(from: "bonjour bonjour")
        [traces, flows, sends, phrases].forEach { $0.write(["word": "bonjour"]) }
        phrases.write(["word": "salut"])
        history.record("Bonjour")
        stats.noteTracedWord()
        practice.record(PracticeVerdict(sentence: "il fait beau", reading: ["il", "fait"], seconds: 2).attempt(at: .now))
        flush()
    }

    private func flush() {
        data.flush()
    }

    @Test func everyCategoryStartsEmpty() {
        #expect(DataCategory.allCases.allSatisfy { !data.hasData(in: $0) })
    }

    @Test func erasingOneCategoryKeepsTheOthers() async {
        await fill()
        #expect(DataCategory.allCases.allSatisfy { data.hasData(in: $0) })
        let traceBytes = await data.bytes(in: [.traces])
        #expect(traceBytes > 0)
        #expect(await data.bytes(in: [.traces, .sentTexts]) > traceBytes)
        data.erase([.traces, .sentTexts])
        flush()
        #expect(await data.bytes(in: [.traces, .sentTexts]) == 0)
        #expect(!data.hasData(in: .traces) && !data.hasData(in: .sentTexts))
        #expect([.learning, .practice, .practiceProgress, .history, .statistics].allSatisfy(data.hasData(in:)))
        data.erase([.practiceProgress])
        flush()
        #expect(!data.hasData(in: .practiceProgress) && practice.log.isEmpty)
        #expect(data.hasData(in: .practice))
    }

    @Test func countsWhatTheSettingsShow() async {
        await fill()
        #expect(data.learnedWords == 1)
        #expect(data.recentTexts == 1)
        #expect(await data.practiceSentences() == 2)
    }

    @Test func exportsEveryFileIntoOneFolder() async throws {
        await fill()
        let folder = directory.appending(path: "Export/Sinea Data", directoryHint: .isDirectory)
        try await data.export(to: folder)
        let exported = try Set(FileManager.default.contentsOfDirectory(atPath: folder.path))
        #expect(
            exported.isSuperset(of: [
                "traces.jsonl", "flows.jsonl", "sends.jsonl", "phrases.jsonl", "personal.json", "activity.json", "practice.json",
            ]))
    }

    @Test func sizesReadAsFileSizes() {
        let english = Locale(identifier: "en_US")
        #expect(0.dataSize(locale: english) == "None")
        #expect(25_200_000.dataSize(locale: english) == "25.2 MB")
        #expect(1_200_000.dataSize(locale: english) == "1.2 MB")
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

    @Test func theEraseMessageNamesOnlyWhatExists() {
        #expect(
            PrivacySettings.eraseTracesMessage(traces: 25_200_000, sentTexts: 1_200_000).hasPrefix(
                "\(25_200_000.dataSize()) of traces and \(1_200_000.dataSize()) of sent texts will be deleted"))
        #expect(PrivacySettings.eraseTracesMessage(traces: 0, sentTexts: 1_200_000).hasPrefix("\(1_200_000.dataSize()) of sent texts will"))
    }
}
