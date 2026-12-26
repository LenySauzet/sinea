import Foundation
import SineaCore
import Testing

struct PracticeLogTests {
    private let start = Date(timeIntervalSince1970: 1_798_761_600)
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        return calendar
    }()

    private func attempt(_ sentence: String, minutes: Double, accuracy: Double = 1, wordsPerMinute: Double = 30) -> PracticeAttempt {
        PracticeAttempt(
            date: start.addingTimeInterval(minutes * 60), sentence: sentence, accuracy: accuracy, wordsPerMinute: wordsPerMinute,
            seconds: 6, misses: accuracy < 1 ? [PracticeAttempt.Miss(word: 0, reading: nil)] : [])
    }

    @Test func theLastSessionStartsAfterAPause() {
        var log = PracticeLog()
        #expect(log.lastSession == nil)
        log.record(attempt("a", minutes: 0, accuracy: 0.2, wordsPerMinute: 5))
        log.record(attempt("b", minutes: 90, accuracy: 0.5, wordsPerMinute: 20))
        log.record(attempt("c", minutes: 100, accuracy: 1, wordsPerMinute: 40))
        let session = log.lastSession
        #expect(session?.attempts.map(\.sentence) == ["b", "c"])
        #expect(session?.accuracy == 0.75)
        #expect(session?.wordsPerMinute == 30)
        #expect(session?.perfect == 1)
    }

    @Test func countsEachMasteredSentenceOnce() {
        var log = PracticeLog()
        log.record(attempt("a", minutes: 0))
        log.record(attempt("a", minutes: 1))
        log.record(attempt("b", minutes: 2, accuracy: 0.8))
        log.record(attempt("c", minutes: 3))
        #expect(log.mastered == 2)
        #expect(log.recent(2).map(\.sentence) == ["c", "b"])
    }

    @Test func streakCountsDaysInARowAndSurvivesUntilTodayIsPractised() {
        var log = PracticeLog()
        let today = Day(start, calendar: calendar)
        #expect(log.streak(endingOn: today, calendar: calendar) == 0)
        for days in [1.0, 2, 4] { log.record(attempt("a", minutes: -days * 24 * 60)) }
        #expect(log.streak(endingOn: today, calendar: calendar) == 2)
        log.record(attempt("a", minutes: 0))
        #expect(log.streak(endingOn: today, calendar: calendar) == 3)
        #expect(log.streak(endingOn: today.advanced(by: 2), calendar: calendar) == 0)
    }

    @Test func keepsTheNewestAttemptsAndRoundTrips() throws {
        var log = PracticeLog()
        for index in 0..<(PracticeLog.capacity + 3) { log.record(attempt("s\(index)", minutes: Double(index))) }
        #expect(log.attempts.count == PracticeLog.capacity)
        #expect(log.attempts.first?.sentence == "s3")
        let decoded = try JSONDecoder().decode(PracticeLog.self, from: JSONEncoder().encode(log))
        #expect(decoded == log)
    }
}
