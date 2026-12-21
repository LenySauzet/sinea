public struct PersonalBests: Equatable, Sendable {
    public struct Record: Equatable, Sendable {
        public let day: Day
        public let value: Double
    }

    public let mostWords: Record?
    public let fastest: Record?
    public let mostAccurate: Record?
    public let activeDays: Int

    init(days: [Day: ActivityTotals]) {
        mostWords = Self.best(in: days) { $0.words > 0 ? Double($0.words) : nil }
        fastest = Self.best(in: days, by: \.wordsPerMinute)
        mostAccurate = Self.best(in: days, by: \.firstTryRate)
        activeDays = days.values.count { $0.words > 0 }
    }

    private static func best(in days: [Day: ActivityTotals], by measure: (ActivityTotals) -> Double?) -> Record? {
        days.compactMap { day, totals in measure(totals).map { Record(day: day, value: $0) } }
            .max { $0.value < $1.value || ($0.value == $1.value && $0.day > $1.day) }
    }
}
