public struct ActivityLog: Codable, Equatable, Sendable {
    public private(set) var days: [Day: ActivityTotals]

    public init(days: [Day: ActivityTotals] = [:]) {
        self.days = days
    }

    public init(from decoder: any Decoder) throws {
        days = try decoder.singleValueContainer().decode([Day: ActivityTotals].self)
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(days)
    }

    public var isEmpty: Bool {
        days.isEmpty
    }

    public var lifetime: ActivityTotals {
        days.values.reduce(ActivityTotals(), +)
    }

    public var personalBests: PersonalBests {
        PersonalBests(days: days)
    }

    public subscript(day: Day) -> ActivityTotals {
        days[day] ?? ActivityTotals()
    }

    public mutating func add(_ totals: ActivityTotals, on day: Day) {
        guard !totals.isEmpty else { return }
        days[day, default: ActivityTotals()] += totals
    }

    public func totals(in range: ClosedRange<Day>) -> ActivityTotals {
        if range.count < days.count {
            return range.reduce(ActivityTotals()) { $0 + self[$1] }
        }
        return days.filter { range.contains($0.key) }.values.reduce(ActivityTotals(), +)
    }

    public func buckets(endingOn last: Day, count: Int, daysEach length: Int = 1) -> [ActivityBucket] {
        guard count > 0, length > 0 else { return [] }
        return (0..<count).reversed().map { index in
            let end = last.advanced(by: -index * length)
            let start = end.advanced(by: 1 - length)
            return ActivityBucket(first: start, last: end, totals: totals(in: start...end))
        }
    }

    public func grid(endingOn last: Day, weeks: Int, firstWeekday: Int = 1) -> ActivityGrid {
        guard weeks > 0 else { return ActivityGrid(weeks: []) }
        let offsetInWeek = (last.weekday - firstWeekday + 7) % 7
        let start = last.advanced(by: -offsetInWeek - (weeks - 1) * 7)
        let thresholds = ActivityGrid.thresholds(forDailyWords: days.values.map(\.words))
        let cells = (start...last).map { day in
            ActivityGrid.Cell(
                day: day, words: self[day].words, level: ActivityGrid.level(forWords: self[day].words, thresholds: thresholds))
        }
        return ActivityGrid(weeks: stride(from: 0, to: cells.count, by: 7).map { Array(cells[$0..<min($0 + 7, cells.count)]) })
    }
}
