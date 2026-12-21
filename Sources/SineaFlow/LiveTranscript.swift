public struct LiveTranscript: Sendable, Equatable {
    public static let confirmations = 2
    public static let settling = 4
    public static let agreementMargin: Float = 3
    private static let rivalCount = 3

    private let settling: Int
    private let agreementMargin: Float
    private let confirmations: Int

    public private(set) var settled: [String] = []
    public private(set) var tentative: [String] = []
    public private(set) var pending = ""
    private var challenger: [String]?
    private var challenges = 0
    private var streaks: [Int] = []

    public init(settling: Int = Self.settling, agreementMargin: Float = Self.agreementMargin, confirmations: Int = Self.confirmations) {
        self.settling = settling
        self.agreementMargin = agreementMargin
        self.confirmations = confirmations
    }

    public var words: [String] { settled + tentative }

    public mutating func update(with reading: FlowReading) {
        pending = reading.pendingLetters
        let best = reading.best
        let shown = words
        if !shown.isEmpty, best != shown, !best.starts(with: shown) {
            let contested = Array(best.prefix(shown.count))
            challenges = challenger == contested ? challenges + 1 : 1
            challenger = contested
            guard challenges >= confirmations else { return }
        }
        challenger = nil
        challenges = 0
        streaks = best.indices.map { index in
            index < shown.count && shown[index] == best[index] && index < streaks.count ? streaks[index] + 1 : 1
        }
        let leading = reading.candidates.first?.score ?? 0
        let rivals = reading.candidates.prefix(Self.rivalCount).filter { leading - $0.score <= agreementMargin }
        let agreed = rivals.reduce(best) { common, candidate in
            Array(zip(common, candidate.words).prefix { $0 == $1 }.map(\.0))
        }
        let steady = streaks.prefix { $0 >= settling }.count
        let firm = max(min(agreed.count, steady, best.count - 1), 0)
        let kept = max(firm, zip(settled, best).prefix { $0 == $1 }.count)
        settled = Array(best.prefix(kept))
        tentative = Array(best.dropFirst(kept))
    }
}
