import Foundation
import SineaCore
import Testing

@testable import Sinea

struct StatsStoreTests {
    let defaults = MemoryDefaults()

    @Test func speedAndAccuracyNeedEnoughData() {
        #expect(TypingStats(words: 10, typingSeconds: 29).wordsPerMinute == nil)
        #expect(TypingStats(words: 30, typingSeconds: 60).wordsPerMinute == 30)
        #expect(TypingStats(tracedWords: 19, correctedWords: 1).firstTryRate == nil)
        #expect(TypingStats(tracedWords: 20, correctedWords: 5).firstTryRate == 0.75)
    }

    @Test func idlePausesCountAsEightSecondsAtMost() {
        let stats = StatsStore(defaults: defaults)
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

    @Test func totalsSurviveARelaunchUntilReset() {
        let stats = StatsStore(defaults: defaults)
        stats.noteTracedWord()
        stats.noteCorrectedWord()
        #expect(StatsStore(defaults: defaults).stats == TypingStats(tracedWords: 1, correctedWords: 1))
        stats.reset()
        #expect(StatsStore(defaults: defaults).stats == TypingStats())
    }
}
