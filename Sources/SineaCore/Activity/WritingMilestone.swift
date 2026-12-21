public enum WritingMilestone: CaseIterable, Sendable {
    case page
    case essay
    case shortStory
    case novella
    case novel

    public var words: Int {
        switch self {
        case .page: 250
        case .essay: 1_500
        case .shortStory: 7_500
        case .novella: 30_000
        case .novel: 80_000
        }
    }

    public static func reached(by words: Int) -> WritingMilestone? {
        allCases.last { words >= $0.words }
    }

    public static func next(after words: Int) -> WritingMilestone? {
        allCases.first { words < $0.words }
    }

    public static func equivalent(of words: Int) -> (milestone: WritingMilestone, count: Double)? {
        reached(by: words).map { ($0, Double(words) / Double($0.words)) }
    }

    public static func progress(towardNextAfter words: Int) -> Double? {
        guard let next = next(after: words) else { return nil }
        let floor = reached(by: words)?.words ?? 0
        return Double(words - floor) / Double(next.words - floor)
    }
}
