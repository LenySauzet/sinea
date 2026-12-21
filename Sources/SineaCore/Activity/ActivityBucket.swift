public struct ActivityBucket: Equatable, Sendable {
    public let first: Day
    public let last: Day
    public let totals: ActivityTotals

    public init(first: Day, last: Day, totals: ActivityTotals) {
        self.first = first
        self.last = last
        self.totals = totals
    }

    public var days: ClosedRange<Day> {
        first...last
    }
}
