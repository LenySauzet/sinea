import Foundation
import SineaCore
import Testing

@testable import Sinea

final class StatsStoreTests {
    let defaults = MemoryDefaults()
    let directory: URL
    let activity: ActivityStore

    init() {
        directory = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString, directoryHint: .isDirectory)
        activity = ActivityStore(directory: directory)
    }

    deinit {
        try? FileManager.default.removeItem(at: directory)
    }

    private func makeStore() -> StatsStore {
        StatsStore(activity: activity, defaults: defaults)
    }

    @Test func speedAndAccuracyNeedEnoughData() {
        #expect(TypingStats(words: 10, typingSeconds: 29).wordsPerMinute == nil)
        #expect(TypingStats(words: 30, typingSeconds: 60).wordsPerMinute == 30)
        #expect(TypingStats(tracedWords: 19, correctedWords: 1).firstTryRate == nil)
        #expect(TypingStats(tracedWords: 20, correctedWords: 5).firstTryRate == 0.75)
    }

    @Test func idlePausesCountAsEightSecondsAtMost() {
        let stats = makeStore()
        let start = Date(timeIntervalSinceReferenceDate: 0)
        stats.noteActivity(at: start)
        stats.noteActivity(at: start.addingTimeInterval(5))
        stats.noteActivity(at: start.addingTimeInterval(65))
        stats.noteTracedWord()
        stats.noteCorrection()
        let tally = stats.finishSession(words: 4)
        #expect(tally == SessionTally(startedAt: start, tracedWords: 1, corrections: 1))
        #expect(stats.stats == TypingStats(words: 4, typingSeconds: 13, tracedWords: 1))
        #expect(stats.finishSession(words: 0) == SessionTally())
    }

    @Test func everySessionIsAlsoCountedForToday() {
        let stats = makeStore()
        let start = Date.now
        stats.noteActivity(at: start)
        stats.noteActivity(at: start.addingTimeInterval(6))
        stats.noteTracedWord()
        stats.noteTracedWord()
        stats.noteCorrectedWord()
        stats.noteCorrection()
        _ = stats.finishSession(words: 5)
        #expect(activity.today == ActivityTotals(words: 5, tracedWords: 2, correctedWords: 1, corrections: 1, sends: 1, activeSeconds: 6))
    }

    @Test func totalsSurviveARelaunchUntilReset() {
        let stats = makeStore()
        stats.noteTracedWord()
        stats.noteCorrectedWord()
        #expect(makeStore().stats == TypingStats(tracedWords: 1, correctedWords: 1))
        stats.reset()
        #expect(makeStore().stats == TypingStats())
        #expect(activity.log.isEmpty)
        #expect(stats.isEmpty)
    }
}
