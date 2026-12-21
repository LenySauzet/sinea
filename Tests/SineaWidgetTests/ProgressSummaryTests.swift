import SineaCore
import Testing

@testable import Sinea

struct ProgressSummaryTests {
    let today = Day(year: 2026, month: 12, day: 21)

    private func log(_ entries: [(Int, ActivityTotals)]) -> ActivityLog {
        var log = ActivityLog()
        for (offset, totals) in entries { log.add(totals, on: today.advanced(by: -offset)) }
        return log
    }

    @Test func aFreshInstallHasNoHistoryAndNoFigures() {
        let summary = ProgressSummary(log: ActivityLog(), range: .month, today: today)
        #expect(!summary.hasHistory)
        #expect(summary.firstTryRate == nil)
        #expect(summary.figures.map { $0.figure($0.value) } == ["–", "0", "–"])
    }

    @Test func statesTheRateWithItsBasisAndTheTrendAgainstThePreviousWindow() {
        let summary = ProgressSummary(
            log: log([
                (2, ActivityTotals(words: 2_000, tracedWords: 2_140, correctedWords: 128, corrections: 40, activeSeconds: 3_600)),
                (40, ActivityTotals(words: 900, tracedWords: 100, correctedWords: 9)),
            ]), range: .month, today: today)
        #expect(DisplayFormat.percent(summary.firstTryRate ?? 0) == "94%")
        #expect(summary.basis == "2,140 words in the last 30 days, up from 91% the month before.")
        let figures = summary.figures
        #expect(figures.map { $0.figure($0.value) } == ["94", "2,000", "33"])
        #expect(figures.map { $0.unit($0.value) } == ["%", nil, "wpm"])
        #expect(figures.map(\.label) == ["right on the first try", "words this month", "average speed"])
        #expect(figures[0].delta == "3 pts")
        #expect(figures[0].basis == "Based on 2,140 words traced in the last 30 days")
    }

    @Test func aLowerOrEqualPreviousRateIsStatedWithoutJudgement() {
        let lower = ProgressSummary(
            log: log([(1, ActivityTotals(tracedWords: 100, correctedWords: 20)), (9, ActivityTotals(tracedWords: 100, correctedWords: 5))]),
            range: .week, today: today)
        #expect(lower.basis == "100 words in the last 7 days, 95% the week before.")
        let same = ProgressSummary(
            log: log([(1, ActivityTotals(tracedWords: 100, correctedWords: 5)), (9, ActivityTotals(tracedWords: 100, correctedWords: 5))]),
            range: .week, today: today)
        #expect(same.basis == "100 words in the last 7 days, same as the week before.")
    }

    @Test func hidesTheTrendAndRateWithoutEnoughTracedWords() {
        let thin = ProgressSummary(
            log: log([(1, ActivityTotals(words: 80, tracedWords: 60, correctedWords: 3)), (9, ActivityTotals(tracedWords: 49))]),
            range: .week, today: today)
        #expect(thin.basis == "60 words in the last 7 days.")
        let empty = ProgressSummary(log: log([(20, ActivityTotals(words: 80, tracedWords: 60))]), range: .week, today: today)
        #expect(empty.hasHistory)
        #expect(empty.firstTryRate == nil)
        #expect(empty.figures[0].figure(empty.figures[0].value) == "–")
        #expect(empty.figures[0].delta == nil)
    }

    @Test func allTimeCountsFromTheFirstDay() {
        let summary = ProgressSummary(
            log: log([(9, ActivityTotals(words: 100, tracedWords: 100)), (0, ActivityTotals(words: 20))]), range: .allTime, today: today)
        #expect(summary.basis == "100 words in all.")
        #expect(summary.figures[1].label == "words in all")
        #expect(summary.figures[1].basis == "Written on 2 days in all")
    }

    @Test func largeWordCountsAreShownInThousands() {
        let summary = ProgressSummary(log: log([(1, ActivityTotals(words: 12_240, tracedWords: 12_204))]), range: .month, today: today)
        #expect(summary.figures[1].figure(summary.figures[1].value) == "12.2")
        #expect(summary.figures[1].unit(summary.figures[1].value) == "K")
    }
}
