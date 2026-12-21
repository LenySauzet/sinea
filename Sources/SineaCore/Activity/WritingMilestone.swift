public enum WritingMilestone: Equatable, Sendable {
    case bookPages
    case magazineArticle
    case shortStory
    case shortNovel
    case novels(Int)

    private static let wordsPerNovel = 90_000
    private static let fixedRungs: [WritingMilestone] = [.bookPages, .magazineArticle, .shortStory, .shortNovel]

    public var words: Int {
        switch self {
        case .bookPages: 1_000
        case .magazineArticle: 5_000
        case .shortStory: 10_000
        case .shortNovel: 40_000
        case .novels(let count): count * Self.wordsPerNovel
        }
    }

    public static func reached(by words: Int) -> WritingMilestone? {
        ladder(upTo: words).last
    }

    public static func ladder(upTo words: Int) -> [WritingMilestone] {
        let novels = words / wordsPerNovel
        return fixedRungs.filter { words >= $0.words } + (0..<novels).map { .novels($0 + 1) }
    }
}
