import Testing

@testable import SineaCore

struct MilestoneTests {
    let start = Day(year: 2026, month: 11, day: 1)

    @Test func anEmptyLogHasNoMilestones() {
        #expect(ActivityLog().milestones.isEmpty)
    }

    @Test func marksTheDayEachLengthIsReachedWithTheTotalThatDay() {
        var log = ActivityLog()
        log.add(ActivityTotals(words: 600, sends: 2), on: start)
        log.add(ActivityTotals(words: 500), on: start.advanced(by: 3))
        log.add(ActivityTotals(words: 9_000), on: start.advanced(by: 5))
        let kinds = log.milestones.map(\.kind)
        #expect(kinds.contains(.firstSend))
        #expect(kinds.contains(.totalWords(.bookPages, total: 1_100)))
        #expect(kinds.contains(.totalWords(.shortStory, total: 10_100)))
        #expect(!kinds.contains(.totalWords(.magazineArticle, total: 10_100)))
        #expect(log.milestones.first?.day == start.advanced(by: 5))
    }

    @Test func keepsOnlyTheLatestBestDayThatClearlyBeatsThePrevious() {
        var log = ActivityLog()
        log.add(ActivityTotals(words: 400), on: start)
        log.add(ActivityTotals(words: 700), on: start.advanced(by: 1))
        log.add(ActivityTotals(words: 760), on: start.advanced(by: 2))
        log.add(ActivityTotals(words: 1_240), on: start.advanced(by: 3))
        let bests = log.milestones.filter { if case .bestDay = $0.kind { true } else { false } }
        #expect(bests == [Milestone(day: start.advanced(by: 3), kind: .bestDay(words: 1_240))])
    }

    @Test func countsDaysWrittenAndAnAccurateWeek() {
        var log = ActivityLog()
        for offset in 0..<30 {
            log.add(ActivityTotals(words: 50, tracedWords: 30, correctedWords: 1), on: start.advanced(by: offset * 2))
        }
        let milestones = log.milestones
        #expect(milestones.contains(Milestone(day: start.advanced(by: 12), kind: .daysWritten(7))))
        #expect(milestones.contains(Milestone(day: start.advanced(by: 58), kind: .daysWritten(30))))
        #expect(milestones.contains(Milestone(day: start.advanced(by: 6), kind: .accurateWeek)))
        #expect(milestones.count { $0.kind == .accurateWeek } == 1)
    }

    @Test func anInaccurateWeekIsNotAMilestone() {
        var log = ActivityLog()
        for offset in 0..<14 {
            log.add(ActivityTotals(words: 50, tracedWords: 20, correctedWords: 5), on: start.advanced(by: offset))
        }
        #expect(!log.milestones.contains { $0.kind == .accurateWeek })
    }
}
