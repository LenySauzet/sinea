import SineaCore

extension Milestone {
    var sentence: String {
        switch kind {
        case .totalWords(let rung, let total):
            "\(DisplayFormat.count(total)) words in all, \(rung.comparison)."
        case .firstSend:
            "Your first text sent with Sinea."
        case .bestDay(let words):
            "Your best day so far: \(DisplayFormat.words(words))."
        case .accurateWeek:
            "Nine words in ten right on the first try, for a whole week."
        case .daysWritten(let days):
            "You’ve written on \(days) different days."
        }
    }
}
