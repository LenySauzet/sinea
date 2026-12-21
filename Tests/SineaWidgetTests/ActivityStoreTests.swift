import Foundation
import SineaCore
import Testing

@testable import Sinea

final class ActivityStoreTests {
    let directory = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString, directoryHint: .isDirectory)
    let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        return calendar
    }()

    deinit {
        try? FileManager.default.removeItem(at: directory)
    }

    private func loaded() async -> ActivityStore {
        let store = ActivityStore(directory: directory, calendar: calendar)
        await store.load()
        return store
    }

    private func writeSends(_ lines: [String]) throws {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try Data(lines.joined(separator: "\n").utf8).write(to: directory.appending(path: "sends.jsonl"))
    }

    private func send(at milliseconds: Int, startedSecondsBefore seconds: Int, original: String, corrections: Int) -> String {
        """
        {"startedAt":\(milliseconds - seconds * 1000),"confirmedAt":\(milliseconds),"insertedAt":\(milliseconds + 500),\
        "original":"\(original)","inserted":"\(original).","tracedWords":3,"corrections":\(corrections)}
        """
    }

    @Test func daysSurviveARelaunch() async {
        let store = await loaded()
        let date = Date(timeIntervalSince1970: 86_400 * 3)
        store.add(ActivityTotals(words: 4, sends: 1), at: date)
        store.add(ActivityTotals(tracedWords: 2), at: date)
        store.flush()
        #expect(await loaded().log[Day(year: 1970, month: 1, day: 4)] == ActivityTotals(words: 4, tracedWords: 2, sends: 1))
    }

    @Test func changesBeforeLoadingAreKept() async {
        let store = ActivityStore(directory: directory, calendar: calendar)
        store.add(ActivityTotals(words: 3), at: Date(timeIntervalSince1970: 0))
        await store.load()
        store.flush()
        #expect(await loaded().log.lifetime.words == 3)
    }

    @Test func backfillsDailyTotalsFromSentTextsOnce() async throws {
        let day = 86_400_000
        try writeSends([
            send(at: day * 2 + 1_000, startedSecondsBefore: 10, original: "un deux trois", corrections: 1),
            send(at: day * 2 + 5_000, startedSecondsBefore: 3_600, original: "quatre", corrections: 0),
            "not json",
            send(at: day * 5, startedSecondsBefore: 4, original: "cinq six", corrections: 2),
        ])
        let store = await loaded()
        #expect(store.log[Day(year: 1970, month: 1, day: 3)] == ActivityTotals(words: 4, corrections: 1, sends: 2, activeSeconds: 18))
        #expect(store.log[Day(year: 1970, month: 1, day: 6)] == ActivityTotals(words: 2, corrections: 2, sends: 1, activeSeconds: 4))
        #expect(store.log.lifetime.tracedWords == 0)
        store.flush()
        try writeSends([])
        #expect(await loaded().log.lifetime.sends == 3)
    }

    @Test func eraseForgetsEveryDay() async {
        let store = await loaded()
        store.add(ActivityTotals(words: 1))
        store.erase()
        store.flush()
        #expect(store.log.isEmpty)
        #expect(await loaded().log.isEmpty)
        #expect(!FileManager.default.fileExists(atPath: directory.appending(path: "activity.json").path))
    }
}
