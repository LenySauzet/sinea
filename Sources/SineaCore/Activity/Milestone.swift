public struct Milestone: Equatable, Sendable {
    public enum Kind: Equatable, Sendable {
        case totalWords(WritingMilestone, total: Int)
        case firstSend
        case bestDay(words: Int)
        case accurateWeek
        case daysWritten(Int)
    }

    public let day: Day
    public let kind: Kind

    public init(day: Day, kind: Kind) {
        self.day = day
        self.kind = kind
    }
}
