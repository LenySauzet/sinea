import Foundation
import SineaCore

nonisolated enum DisplayFormat {
    static let numbers = Locale(identifier: "en_US")
    private static let english = Locale(identifier: "en_GB")
    private static let monthNames = english.calendar.shortMonthSymbols
    private static let fullMonthNames = english.calendar.monthSymbols
    private static let weekdayNames = english.calendar.shortWeekdaySymbols

    static func count(_ value: Int) -> String {
        value.formatted(.number.locale(numbers))
    }

    static func counted(_ value: Int, _ singular: String, _ plural: String) -> String {
        "\(count(value)) \(value == 1 ? singular : plural)"
    }

    static func percent(_ rate: Double) -> String {
        "\(percentage(rate))%"
    }

    static func percentage(_ rate: Double) -> Int {
        Int((rate * 100).rounded())
    }

    static func words(_ value: Int) -> String {
        counted(value, "word", "words")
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

    static func relative(_ date: Date, now: Date, calendar: Calendar = .current) -> String {
        let seconds = now.timeIntervalSince(date)
        if seconds < 60 { return "Just now" }
        if seconds < 3_600 { return "\(Int(seconds / 60)) min ago" }
        if calendar.isDate(date, inSameDayAs: now) { return "\(Int(seconds / 3_600)) h ago" }
        return self.date(date, today: now, calendar: calendar)
    }

    static func longDay(_ day: Day) -> String {
        let (_, month, date) = day.components
        return "\(date) \(fullMonthNames[month - 1])"
    }

    static func fullDay(_ day: Day) -> String {
        let (year, month, date) = day.components
        return "\(date) \(fullMonthNames[month - 1]) \(year)"
    }

    static func seconds(_ seconds: Double) -> String {
        seconds.formatted(.number.precision(.fractionLength(1)).locale(numbers)) + " s"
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
