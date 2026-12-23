import SineaCore

extension Milestone {
    var key: String {
        switch kind {
        case .totalWords(let rung, _): "words-\(rung.words)"
        case .firstSend: "first-send"
        case .bestDay(let words): "best-day-\(words)"
        case .accurateWeek: "accurate-week"
        case .daysWritten(let days): "days-\(days)"
        }
    }
}
