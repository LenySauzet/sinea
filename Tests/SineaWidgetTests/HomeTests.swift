import Foundation
import SineaCore
import Testing

@testable import Sinea

final class HomeTests {
    let directory = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString, directoryHint: .isDirectory)
    let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Paris") ?? .gmt
        return calendar
    }()

    deinit {
        try? FileManager.default.removeItem(at: directory)
    }

    private func sent(
        _ text: String, traced: String? = nil, year: Int = 2026, month: Int = 12, day: Int, hour: Int, minute: Int = 0
    ) -> SentText {
        let date = calendar.date(from: DateComponents(year: year, month: month, day: day, hour: hour, minute: minute)) ?? .now
        return SentText(
            startedAt: nil, confirmedAt: date, insertedAt: date, original: traced ?? text, inserted: text, tracedWords: 1, corrections: 0)
    }

    @Test func groupsTextsByDayNewestFirst() {
        let texts = [
            sent("a", day: 21, hour: 9), sent("b", day: 23, hour: 8), sent("c", day: 22, hour: 23, minute: 59),
            sent("d", day: 23, hour: 18), sent("e", day: 22, hour: 0),
        ]
        let days = SentDay.group(texts, calendar: calendar)
        #expect(
            days.map(\.day) == [
                Day(year: 2026, month: 12, day: 23), Day(year: 2026, month: 12, day: 22), Day(year: 2026, month: 12, day: 21),
            ])
        #expect(days.map { $0.texts.map(\.inserted) } == [["d", "b"], ["c", "e"], ["a"]])
    }

    @Test func editedMeansTheCleanUpChangedTheText() {
        #expect(!sent("Bonjour", day: 23, hour: 9).isEdited)
        #expect(!sent("Bonjour", traced: " Bonjour ", day: 23, hour: 9).isEdited)
        #expect(sent("Bonjour, à demain.", traced: "bonjour a demain", day: 23, hour: 9).isEdited)
    }

    @Test func searchIgnoresCaseAndAccentsAndLooksInWhatWasTraced() async {
        let journal = Journal(name: "sends", directory: directory)
        let cinema = sent("On se retrouve devant le Cinéma.", day: 23, hour: 9)
        let edited = sent("Le ticket est prêt.", traced: "le ticket est pret pour lundi", day: 22, hour: 9)
        let other = sent("Merci !", day: 21, hour: 9)
        for text in [cinema, edited, other] { journal.write(text) }
        let history = SentHistory(journal: journal)
        await history.load()
        #expect(history.texts(matching: "") == [cinema, edited, other])
        #expect(history.texts(matching: "   ") == [cinema, edited, other])
        #expect(history.texts(matching: "cinema") == [cinema])
        #expect(history.texts(matching: "PRET") == [edited])
        #expect(history.texts(matching: " lundi ") == [edited])
        #expect(history.texts(matching: "retrouve devant") == [cinema])
        #expect(history.texts(matching: "absent").isEmpty)
    }

    @Test func dayTitlesSayTodayAndYesterdayThenTheDate() {
        let today = Day(year: 2026, month: 12, day: 23)
        #expect(DisplayFormat.day(today, today: today) == "Today")
        #expect(DisplayFormat.day(today.advanced(by: -1), today: today) == "Yesterday")
        #expect(DisplayFormat.day(today.advanced(by: -4), today: today) == "19 Dec")
    }

    @Test func historyDeletesFromDiskAndUndoBringsItBack() async {
        let journal = Journal(name: "sends", directory: directory)
        let first = sent("Bonjour", day: 22, hour: 9)
        let second = sent("À demain", day: 23, hour: 10)
        journal.write(first)
        journal.write(second)
        let history = SentHistory(journal: journal)
        await history.load()
        #expect(history.texts == [second, first])
        history.remove(second)
        #expect(history.texts == [first])
        #expect(await journal.records(of: SentText.self) == [first])
        history.restore(second)
        #expect(history.texts == [second, first])
        let reloaded = SentHistory(journal: journal)
        await reloaded.load()
        #expect(reloaded.texts == [second, first])
    }

    @Test func welcomeUsesTheFirstWordOfTheFullName() {
        #expect(HomeGreeting.title(fullName: "Léa Martin", isReturning: true) == "Welcome back, *Léa*")
        #expect(HomeGreeting.title(fullName: "  Jean-Luc  Picard ", isReturning: true) == "Welcome back, *Jean-Luc*")
        #expect(HomeGreeting.title(fullName: "", isReturning: true) == "Welcome *back*")
        #expect(HomeGreeting.title(fullName: "  ", isReturning: true) == "Welcome *back*")
        #expect(HomeGreeting.title(fullName: "Léa Martin", isReturning: false) == "Welcome, *Léa*")
        #expect(HomeGreeting.title(fullName: "", isReturning: false) == "Welcome to *Sinea*")
        #expect(HomeGreeting.firstName(from: "*") == nil)
    }

    @Test func discoveryChangesEachDayAndCyclesThroughEveryTip() {
        let start = Day(year: 2026, month: 12, day: 23)
        let week = (0..<Discovery.allCases.count).map { Discovery.of(start.advanced(by: $0)) }
        #expect(Set(week) == Set(Discovery.allCases))
        #expect(Discovery.of(start) == Discovery.of(start))
        #expect(Discovery.of(start.advanced(by: Discovery.allCases.count)) == Discovery.of(start))
        #expect(Discovery.of(Day(ordinal: -1)) == Discovery.allCases.last)
    }

    @Test func discoveryOpensTheSectionItTalksAbout() {
        #expect(Discovery.wholeSentence.destination == .gestures)
        #expect(Discovery.snippets.destination == .snippets)
        #expect(Discovery.dictionary.actionTitle == "Open Dictionary")
    }
}
