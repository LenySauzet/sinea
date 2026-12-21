public struct ActivityGrid: Equatable, Sendable {
    public struct Cell: Equatable, Sendable {
        public let day: Day
        public let words: Int
        public let level: Int
    }

    public static let levelThresholds = [1, 50, 150, 300]

    public let weeks: [[Cell]]

    init(weeks: [[Cell]]) {
        self.weeks = weeks
    }

    public static func level(forWords words: Int) -> Int {
        levelThresholds.lastIndex { words >= $0 }.map { $0 + 1 } ?? 0
    }
}
