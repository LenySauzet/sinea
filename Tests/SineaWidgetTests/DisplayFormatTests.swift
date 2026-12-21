import SineaCore
import Testing

@testable import Sinea

struct DisplayFormatTests {
    let today = Day(year: 2026, month: 12, day: 21)

    @Test func datesAreRelativeThenShortThenWithTheYear() {
        #expect(DisplayFormat.day(today, today: today) == "Today")
        #expect(DisplayFormat.day(today.advanced(by: -1), today: today) == "Yesterday")
        #expect(DisplayFormat.day(Day(year: 2026, month: 12, day: 3), today: today) == "3 Dec")
        #expect(DisplayFormat.day(Day(year: 2025, month: 12, day: 3), today: today) == "3 Dec 2025")
        #expect(DisplayFormat.longDay(Day(year: 2026, month: 12, day: 3)) == "3 December")
    }

    @Test func numbersUseDigitsAndSeparators() {
        #expect(DisplayFormat.count(12_400) == "12,400")
        #expect(DisplayFormat.words(1) == "1 word")
        #expect(DisplayFormat.words(1_240) == "1,240 words")
        #expect(DisplayFormat.percent(0.936) == "94%")
        #expect(DisplayFormat.weekday(today.weekday) == "Mon")
        #expect(DisplayFormat.counted(1, "sentence", "sentences") == "1 sentence")
        #expect(DisplayFormat.seconds(4.24) == "4.2 s")
        #expect(DisplayFormat.fullDay(today) == "21 December 2026")
    }

    @Test func durationsRoundToMinutes() {
        #expect(DisplayFormat.duration(seconds: 20) == "1 min")
        #expect(DisplayFormat.duration(seconds: 480) == "8 min")
        #expect(DisplayFormat.duration(seconds: 3_600) == "1 h")
        #expect(DisplayFormat.duration(seconds: 7_900) == "2 h 12 min")
    }

    @Test func milestonesReadAsPlainSentences() {
        let day = today
        #expect(
            Milestone(day: day, kind: .totalWords(.shortStory, total: 12_400)).sentence
                == "12,400 words in all, about the length of a short story.")
        #expect(Milestone(day: day, kind: .totalWords(.bookPages, total: 1_020)).sentence == "1,020 words in all, about three book pages.")
        #expect(
            Milestone(day: day, kind: .totalWords(.novels(2), total: 181_000)).sentence
                == "181,000 words in all, about the length of 2 novels.")
        #expect(Milestone(day: day, kind: .bestDay(words: 1_240)).sentence == "Your best day so far: 1,240 words.")
        #expect(Milestone(day: day, kind: .daysWritten(30)).sentence == "You’ve written on 30 different days.")
    }
}
