public struct ActivityGrid: Equatable, Sendable {
    public struct Cell: Equatable, Sendable {
        public let day: Day
        public let words: Int
        public let level: Int
    }

    public static let defaultThresholds = [1, 100, 300, 700]
    static let adaptiveActiveDays = 30
    private static let adaptivePercentile = 0.9

    public let weeks: [[Cell]]

    init(weeks: [[Cell]]) {
        self.weeks = weeks
    }

    public static func thresholds(forDailyWords words: some Sequence<Int>) -> [Int] {
        let active = words.filter { $0 > 0 }.sorted()
        guard active.count >= adaptiveActiveDays else { return defaultThresholds }
        let high = active[Int((Double(active.count - 1) * adaptivePercentile).rounded())]
        let low = max(2, high / 7)
        let middle = max(low + 1, high * 3 / 7)
        return [1, low, middle, max(middle + 1, high)]
    }

    public static func level(forWords words: Int, thresholds: [Int] = defaultThresholds) -> Int {
        thresholds.lastIndex { words >= $0 }.map { $0 + 1 } ?? 0
    }
}
