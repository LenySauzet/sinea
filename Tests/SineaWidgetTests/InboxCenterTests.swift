import Foundation
import SineaCore
import Testing

@testable import Sinea

final class InboxCenterTests {
    let file = FileManager.default.temporaryDirectory.appending(path: "inbox-\(UUID().uuidString).json")
    let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        return calendar
    }()
    var now = Date(timeIntervalSince1970: 1_798_761_600 + 15 * 3_600)
    var signals = InboxCenter.Signals()

    deinit {
        try? FileManager.default.removeItem(at: file)
        try? FileManager.default.removeItem(at: file.appendingPathExtension("bak"))
    }

    private var today: Day {
        Day(now, calendar: calendar)
    }

    private func center() async -> InboxCenter {
        let center = InboxCenter(fileURL: file, calendar: calendar, now: { [unowned self] in now }) { [unowned self] in signals }
        await center.start()
        return center
    }

    private func milestone(_ daysAgo: Int, _ kind: Milestone.Kind = .firstSend) -> Milestone {
        Milestone(day: today.advanced(by: -daysAgo), kind: kind)
    }

    @Test func derivesOnlyWhatIsReal() {
        #expect(InboxCenter.kinds(from: InboxCenter.Signals(), today: today).isEmpty)
        let signals = InboxCenter.Signals(
            update: AvailableUpdate(version: "0.2.0"), milestones: [milestone(2), milestone(40, .daysWritten(7))], learnedWords: 260,
            attention: .pasting, license: .trial(ends: now, daysLeft: 2))
        #expect(
            InboxCenter.kinds(from: signals, today: today) == [
                .update(AvailableUpdate(version: "0.2.0")), .permission(.pasting), .trialEnding(daysLeft: 2), .learnedWords(250),
                .milestone(milestone(2)),
            ])
    }

    @Test func remindsOfTheTrialOnlyNearItsEnd() {
        let early = InboxCenter.Signals(license: .trial(ends: now, daysLeft: InboxCenter.trialEndingDays + 1))
        #expect(InboxCenter.kinds(from: early, today: today).isEmpty)
        #expect(InboxCenter.kinds(from: InboxCenter.Signals(license: .trialExpired(ended: now)), today: today) == [.trialEnded])
        #expect(InboxCenter.kinds(from: InboxCenter.Signals(learnedWords: 24), today: today).isEmpty)
    }

    @Test func keepsOnlyTheMostRecentMilestones() {
        let many = (0..<8).map { milestone($0, .daysWritten($0 + 1)) }
        let kinds = InboxCenter.kinds(from: InboxCenter.Signals(milestones: many), today: today)
        #expect(kinds == many.prefix(InboxCenter.milestoneLimit).map { .milestone($0) })
    }

    @Test func listsNewestFirstAndDatesPastMilestonesOnTheirDay() async {
        signals = InboxCenter.Signals(milestones: [milestone(1)], learnedWords: 30)
        let inbox = await center()
        #expect(inbox.items.map(\.id) == ["words-25", "milestone-\(today.advanced(by: -1))-first-send"])
        #expect(inbox.items[0].date == now)
        #expect(Day(inbox.items[1].date, calendar: calendar) == today.advanced(by: -1))
        #expect(inbox.unreadCount == 2)
    }

    @Test func readStateSurvivesARelaunch() async {
        signals = InboxCenter.Signals(update: AvailableUpdate(version: "0.2.0"), learnedWords: 120)
        let first = await center()
        first.markRead("update-0.2.0")
        #expect(first.unreadCount == 1)
        now = now.addingTimeInterval(3_600)
        signals.learnedWords = 300
        first.refresh()
        #expect(first.items.first?.id == "words-250")
        first.markAllRead()
        #expect(first.unreadCount == 0)
        try? await Task.sleep(for: .milliseconds(200))
        let second = await center()
        #expect(second.items.map(\.id) == ["words-250", "update-0.2.0"])
        #expect(second.unreadCount == 0)
        #expect(second.items.last?.date == Date(timeIntervalSince1970: 1_798_761_600 + 15 * 3_600))
    }

    @Test func aProblemThatComesBackIsNewAgain() async {
        signals = InboxCenter.Signals(attention: .pasting)
        let inbox = await center()
        inbox.markAllRead()
        signals.attention = nil
        inbox.refresh()
        #expect(inbox.items.isEmpty)
        now = now.addingTimeInterval(7_200)
        signals.attention = .pasting
        inbox.refresh()
        #expect(inbox.unreadCount == 1)
        #expect(inbox.items.first?.date == now)
    }

    @Test func followsItsSignals() async {
        let updates = UpdateCenter(configuration: nil)
        let inbox = InboxCenter(fileURL: file, calendar: calendar, now: { [unowned self] in now }) {
            InboxCenter.Signals(update: updates.available)
        }
        await inbox.start()
        #expect(inbox.items.isEmpty)
        updates.available = AvailableUpdate(version: "0.2.0")
        try? await Task.sleep(for: .milliseconds(50))
        #expect(inbox.items.map(\.id) == ["update-0.2.0"])
    }
}
