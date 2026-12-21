import SineaCore

struct ProgressSummary {
    static let minimumTracedWords = 50

    let range: ProgressRange
    let totals: ActivityTotals
    let previous: ActivityTotals?
    let dayCount: Int
    let activeDays: Int
    let hasHistory: Bool

    init(log: ActivityLog, range: ProgressRange, today: Day) {
        self.range = range
        let first: Day
        if let length = range.length {
            first = today.advanced(by: 1 - length)
            previous = log.totals(in: first.advanced(by: -length)...first.advanced(by: -1))
        } else {
            first = min(log.days.keys.min() ?? today, today)
            previous = nil
        }
        let days = first...today
        totals = log.totals(in: days)
        dayCount = days.count
        activeDays = log.days.count { days.contains($0.key) && $0.value.words > 0 }
        let lifetime = log.lifetime
        hasHistory = max(lifetime.words, lifetime.tracedWords) >= Self.minimumTracedWords
    }

    var firstTryRate: Double? {
        Self.rate(of: totals)
    }

    var previousRate: Double? {
        previous.flatMap(Self.rate(of:))
    }

    var basis: String {
        let words = "\(DisplayFormat.words(totals.tracedWords)) \(range.span)"
        guard let rate = firstTryRate, let previousRate else { return "\(words)." }
        let now = DisplayFormat.percentage(rate)
        let before = DisplayFormat.percentage(previousRate)
        if now > before { return "\(words), up from \(before)% \(range.previousSpan)." }
        if now == before { return "\(words), same as \(range.previousSpan)." }
        return "\(words), \(before)% \(range.previousSpan)."
    }

    var spokenHero: String {
        guard let rate = firstTryRate else { return "" }
        return
            "\(DisplayFormat.percentage(rate)) percent of traced words were right on the first try, based on \(DisplayFormat.words(totals.tracedWords)) \(range.span)"
    }

    var missingRate: String {
        "Trace about \(Self.minimumTracedWords) words \(range.span) to see how often Sinea gets them right on the first try."
    }

    var facts: [ProgressFact] {
        var facts: [ProgressFact] = []
        if let speed = totals.wordsPerMinute {
            facts.append(ProgressFact(value: DisplayFormat.count(Int(speed.rounded())), unit: "wpm", label: "Average speed"))
        }
        if totals.words > 0 {
            facts.append(ProgressFact(value: DisplayFormat.count(totals.words), label: range.wordsLabel))
        }
        if activeDays > 0 {
            facts.append(
                ProgressFact(value: DisplayFormat.count(activeDays), unit: "of \(DisplayFormat.count(dayCount))", label: "Days you wrote"))
        }
        if totals.corrections > 0 {
            facts.append(ProgressFact(value: DisplayFormat.count(totals.corrections), label: "Fixes by cleanup"))
        }
        return facts
    }

    private static func rate(of totals: ActivityTotals) -> Double? {
        totals.tracedWords >= minimumTracedWords ? Double(totals.firstTryWords) / Double(totals.tracedWords) : nil
    }
}
