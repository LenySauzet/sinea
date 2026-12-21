import Foundation
import Testing

@testable import SineaCore

struct ActivityLogTests {
    let today = Day(year: 2026, month: 12, day: 21)

    @Test func addsUpEachDayAndIgnoresEmptyChanges() {
        var log = ActivityLog()
        log.add(ActivityTotals(words: 10, sends: 1), on: today)
        log.add(ActivityTotals(tracedWords: 4, correctedWords: 1), on: today)
        log.add(ActivityTotals(), on: today.advanced(by: -1))
        #expect(log[today] == ActivityTotals(words: 10, tracedWords: 4, correctedWords: 1, sends: 1))
        #expect(log.days.count == 1)
        #expect(log[today].firstTryWords == 3)
    }

    @Test func derivedRatesNeedEnoughData() {
        #expect(ActivityTotals(words: 10, activeSeconds: 29).wordsPerMinute == nil)
        #expect(ActivityTotals(words: 30, activeSeconds: 60).wordsPerMinute == 30)
        #expect(ActivityTotals(tracedWords: 19).firstTryRate == nil)
        #expect(ActivityTotals(tracedWords: 20, correctedWords: 5).firstTryRate == 0.75)
    }

    @Test func bucketsCoverConsecutiveDaysOrWeeksEndingToday() {
        var log = ActivityLog()
        log.add(ActivityTotals(words: 5), on: today)
        log.add(ActivityTotals(words: 7), on: today.advanced(by: -2))
        log.add(ActivityTotals(words: 100), on: today.advanced(by: -9))
        let week = log.buckets(endingOn: today, count: 7)
        #expect(week.count == 7)
        #expect(week.first?.first == today.advanced(by: -6))
        #expect(week.map(\.totals.words) == [0, 0, 0, 0, 7, 0, 5])
        let weeks = log.buckets(endingOn: today, count: 2, daysEach: 7)
        #expect(weeks.map(\.totals.words) == [100, 12])
        #expect(weeks[0].days == today.advanced(by: -13)...today.advanced(by: -7))
        #expect(log.totals(in: today.advanced(by: -30)...today).words == 112)
        #expect(log.lifetime.words == 112)
    }

    @Test func gridStartsOnTheFirstWeekdayAndStopsToday() throws {
        var log = ActivityLog()
        log.add(ActivityTotals(words: 320), on: today)
        let grid = log.grid(endingOn: today, weeks: 20, firstWeekday: 2)
        #expect(grid.weeks.count == 20)
        #expect(grid.weeks.dropLast().allSatisfy { $0.count == 7 })
        #expect(grid.weeks.allSatisfy { $0.first?.day.weekday == 2 })
        let last = try #require(grid.weeks.last?.last)
        #expect(last.day == today)
        #expect(last.level == 3)
        let sundayStart = log.grid(endingOn: today, weeks: 1, firstWeekday: 1)
        #expect(
            sundayStart.weeks == [
                [today.advanced(by: -1), today].map {
                    ActivityGrid.Cell(day: $0, words: log[$0].words, level: ActivityGrid.level(forWords: log[$0].words))
                }
            ])
    }

    @Test func levelsFollowFixedBandsUntilThereAreThirtyActiveDays() {
        #expect([0, 1, 99, 100, 299, 300, 699, 700, 5_000].map { ActivityGrid.level(forWords: $0) } == [0, 1, 1, 2, 2, 3, 3, 4, 4])
        #expect(ActivityGrid.thresholds(forDailyWords: Array(repeating: 2_000, count: 29)) == ActivityGrid.defaultThresholds)
        let busy = ActivityGrid.thresholds(forDailyWords: (1...30).map { $0 * 100 } + [0, 0])
        #expect(busy == [1, 385, 1_157, 2_700])
        #expect(ActivityGrid.thresholds(forDailyWords: Array(repeating: 1, count: 40)) == [1, 2, 3, 4])
    }

    @Test func personalBestsPickTheBestQualifyingDay() {
        var log = ActivityLog()
        log.add(ActivityTotals(words: 300, tracedWords: 25, correctedWords: 5, activeSeconds: 600), on: today.advanced(by: -3))
        log.add(ActivityTotals(words: 120, tracedWords: 30, correctedWords: 1, activeSeconds: 120), on: today.advanced(by: -1))
        log.add(ActivityTotals(words: 50, tracedWords: 5, activeSeconds: 10), on: today)
        let bests = log.personalBests
        #expect(bests.mostWords == PersonalBests.Record(day: today.advanced(by: -3), value: 300))
        #expect(bests.fastest == PersonalBests.Record(day: today.advanced(by: -1), value: 60))
        #expect(bests.mostAccurate?.day == today.advanced(by: -1))
        #expect(bests.activeDays == 3)
        #expect(ActivityLog().personalBests.mostWords == nil)
    }

    @Test func encodesAsADictionaryOfDays() throws {
        var log = ActivityLog()
        log.add(ActivityTotals(words: 2, sends: 1), on: today)
        let data = try JSONEncoder().encode(log)
        #expect(String(data: data, encoding: .utf8)?.hasPrefix(#"{"2026-12-21":{"#) == true)
        #expect(try JSONDecoder().decode(ActivityLog.self, from: data) == log)
        #expect(try JSONDecoder().decode(ActivityLog.self, from: Data(#"{"2026-12-21":{"words":3}}"#.utf8))[today].words == 3)
    }
}
