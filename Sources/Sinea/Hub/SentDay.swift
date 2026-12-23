import Foundation
import SineaCore

nonisolated struct SentDay: Identifiable {
    let day: Day
    var texts: [SentText]

    var id: Day { day }

    static func group(_ texts: [SentText], calendar: Calendar = .current) -> [SentDay] {
        var days: [SentDay] = []
        for text in texts.sorted(by: { $0.insertedAt > $1.insertedAt }) {
            let day = Day(text.insertedAt, calendar: calendar)
            if days.last?.day == day {
                days[days.count - 1].texts.append(text)
            } else {
                days.append(SentDay(day: day, texts: [text]))
            }
        }
        return days
    }
}
