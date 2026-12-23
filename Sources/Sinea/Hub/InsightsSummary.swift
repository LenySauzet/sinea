import SineaCore

struct InsightsSummary {
    static let minimumTracedWords = 50

    let range: InsightsRange
    let totals: ActivityTotals
    let previous: ActivityTotals?
    let dayCount: Int
    let activeDays: Int
    let hasHistory: Bool

    init(log: ActivityLog, range: InsightsRange, today: Day) {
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

    var rateDelta: Int? {
        guard let rate = firstTryRate, let previousRate else { return nil }
        let delta = DisplayFormat.percentage(rate) - DisplayFormat.percentage(previousRate)
        return delta > 0 ? delta : nil
    }

    var figures: [InsightsFigure] {
        [
            InsightsFigure(
                format: .percent, value: firstTryRate, label: "right on the first try",
                delta: rateDelta.map { "\($0) \($0 == 1 ? "pt" : "pts")" },
                spokenDelta: rateDelta.map { "Up \($0) \($0 == 1 ? "point" : "points") from \(range.previousSpan)" },
                basis: firstTryRate == nil ? missingRate : "Based on \(DisplayFormat.words(totals.tracedWords)) traced \(range.span)"),
            InsightsFigure(
                format: .compact, value: Double(totals.words), label: range.wordsLabel.lowercased(),
                basis: "Written on \(DisplayFormat.counted(activeDays, "day", "days")) \(range.span)"),
            InsightsFigure(
                format: .speed, value: totals.wordsPerMinute, label: "average speed",
                basis: "Words per minute while writing, \(range.span)"),
        ]
    }

    private static func rate(of totals: ActivityTotals) -> Double? {
        totals.tracedWords >= minimumTracedWords ? Double(totals.firstTryWords) / Double(totals.tracedWords) : nil
    }
}
