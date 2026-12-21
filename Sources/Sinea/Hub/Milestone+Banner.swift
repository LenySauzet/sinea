import SineaCore

extension Milestone {
    var bannerID: String {
        let (year, month, date) = day.components
        let kind =
            switch kind {
            case .totalWords(_, let total): "words-\(total)"
            case .firstSend: "first-send"
            case .bestDay(let words): "best-day-\(words)"
            case .accurateWeek: "accurate-week"
            case .daysWritten(let days): "days-\(days)"
            }
        return "milestone-\(year)-\(month)-\(date)-\(kind)"
    }

    var headline: String {
        switch kind {
        case .totalWords(let rung, let total): "\(DisplayFormat.words(total)). *\(rung.shortComparison)*"
        case .firstSend: "Your first text, *sent.*"
        case .bestDay(let words): "\(DisplayFormat.words(words)) in a day. *Your best yet.*"
        case .accurateWeek: "Nine in ten, *right first time.*"
        case .daysWritten(let days): "\(days) days of *writing.*"
        }
    }

    var message: String {
        let date = DisplayFormat.longDay(day)
        return switch kind {
        case .totalWords: "You crossed it on \(date), writing by hand on your trackpad."
        case .firstSend: "On \(date), Sinea typed it into an app for you."
        case .bestDay: "You set it on \(date)."
        case .accurateWeek: "For a whole week up to \(date), nine traced words in ten were right on the first try."
        case .daysWritten: "You got there on \(date). Any day you write counts."
        }
    }
}
