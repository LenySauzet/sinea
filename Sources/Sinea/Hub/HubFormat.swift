import Foundation
import SineaCore

nonisolated enum HubFormat {
    private static let english = Locale(identifier: "en_GB")
    private static let monthNames = english.calendar.shortMonthSymbols
    private static let fullMonthNames = english.calendar.monthSymbols
    private static let weekdayNames = english.calendar.shortWeekdaySymbols

    static func count(_ value: Int) -> String {
        value.formatted(.number.locale(Locale(identifier: "en_US")))
    }

    static func percent(_ rate: Double) -> String {
        "\(percentage(rate))%"
    }

    static func percentage(_ rate: Double) -> Int {
        Int((rate * 100).rounded())
    }

    static func words(_ value: Int) -> String {
        value == 1 ? "1 word" : "\(count(value)) words"
    }

    static func day(_ day: Day, today: Day) -> String {
        switch day.distance(to: today) {
        case 0: return "Today"
        case 1: return "Yesterday"
        default:
            let (year, month, date) = day.components
            let short = "\(date) \(monthNames[month - 1])"
            return year == today.components.year ? short : "\(short) \(year)"
        }
    }

    static func date(_ date: Date, today: Date, calendar: Calendar = .current) -> String {
        day(Day(date, calendar: calendar), today: Day(today, calendar: calendar))
    }

    static func longDay(_ day: Day) -> String {
        let (_, month, date) = day.components
        return "\(date) \(fullMonthNames[month - 1])"
    }

    static func weekday(_ weekday: Int) -> String {
        weekdayNames[(weekday - 1) % 7]
    }

    static func monthName(_ month: Int) -> String {
        monthNames[month - 1]
    }

    static func duration(seconds: Double) -> String {
        let minutes = max(1, Int((seconds / 60).rounded()))
        guard minutes >= 60 else { return minutes == 1 ? "1 min" : "\(minutes) min" }
        let rest = minutes % 60
        return rest == 0 ? "\(minutes / 60) h" : "\(minutes / 60) h \(rest) min"
    }
}
