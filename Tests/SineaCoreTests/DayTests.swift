import Foundation
import Testing

@testable import SineaCore

struct DayTests {
    @Test func civilDatesRoundTripThroughOrdinals() {
        #expect(Day(year: 1970, month: 1, day: 1).ordinal == 0)
        #expect(Day(year: 2000, month: 3, day: 1).ordinal == 11_017)
        for ordinal in stride(from: -800_000, through: 800_000, by: 997) {
            let (year, month, day) = Day(ordinal: ordinal).components
            #expect(Day(year: year, month: month, day: day).ordinal == ordinal)
        }
    }

    @Test func leapDaysAndWeekdaysFollowTheGregorianCalendar() {
        #expect(Day(year: 2024, month: 2, day: 29).advanced(by: 1) == Day(year: 2024, month: 3, day: 1))
        #expect(Day(year: 2100, month: 2, day: 28).advanced(by: 1) == Day(year: 2100, month: 3, day: 1))
        #expect(Day(year: 1970, month: 1, day: 1).weekday == 5)
        #expect(Day(year: 2026, month: 12, day: 21).weekday == 2)
        #expect(Day(year: 1969, month: 12, day: 28).weekday == 1)
    }

    @Test func readsTheLocalDayOfADate() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try #require(TimeZone(identifier: "Europe/Paris"))
        let lateEvening = try #require(ISO8601DateFormatter().date(from: "2026-12-21T23:30:00Z"))
        #expect(Day(lateEvening, calendar: calendar) == Day(year: 2026, month: 12, day: 22))
        #expect(Day(year: 2026, month: 12, day: 22).start(in: calendar) == ISO8601DateFormatter().date(from: "2026-12-21T23:00:00Z"))
    }

    @Test func encodesAsAnIsoDayAndAsADictionaryKey() throws {
        let days = [Day(year: 2026, month: 1, day: 5): 3]
        let json = try #require(String(data: JSONEncoder().encode(days), encoding: .utf8))
        #expect(json == #"{"2026-01-05":3}"#)
        #expect(try JSONDecoder().decode([Day: Int].self, from: Data(json.utf8)) == days)
        #expect(Day("2026-13-01") == nil)
    }
}
