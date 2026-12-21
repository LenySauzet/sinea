import Foundation

public struct ActivityTotals: Codable, Equatable, Sendable {
    public static let minimumActiveSeconds = 30.0
    public static let minimumTracedWords = 20

    public var words: Int
    public var tracedWords: Int
    public var correctedWords: Int
    public var corrections: Int
    public var sends: Int
    public var activeSeconds: Double

    public init(
        words: Int = 0, tracedWords: Int = 0, correctedWords: Int = 0, corrections: Int = 0, sends: Int = 0, activeSeconds: Double = 0
    ) {
        self.words = words
        self.tracedWords = tracedWords
        self.correctedWords = correctedWords
        self.corrections = corrections
        self.sends = sends
        self.activeSeconds = activeSeconds
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        words = try container.decodeIfPresent(Int.self, forKey: .words) ?? 0
        tracedWords = try container.decodeIfPresent(Int.self, forKey: .tracedWords) ?? 0
        correctedWords = try container.decodeIfPresent(Int.self, forKey: .correctedWords) ?? 0
        corrections = try container.decodeIfPresent(Int.self, forKey: .corrections) ?? 0
        sends = try container.decodeIfPresent(Int.self, forKey: .sends) ?? 0
        activeSeconds = try container.decodeIfPresent(Double.self, forKey: .activeSeconds) ?? 0
    }

    public var isEmpty: Bool {
        self == ActivityTotals()
    }

    public var firstTryWords: Int {
        max(tracedWords - correctedWords, 0)
    }

    public var wordsPerMinute: Double? {
        activeSeconds >= Self.minimumActiveSeconds ? Double(words) / (activeSeconds / 60) : nil
    }

    public var firstTryRate: Double? {
        tracedWords >= Self.minimumTracedWords ? Double(firstTryWords) / Double(tracedWords) : nil
    }

    public static func + (lhs: ActivityTotals, rhs: ActivityTotals) -> ActivityTotals {
        ActivityTotals(
            words: lhs.words + rhs.words,
            tracedWords: lhs.tracedWords + rhs.tracedWords,
            correctedWords: lhs.correctedWords + rhs.correctedWords,
            corrections: lhs.corrections + rhs.corrections,
            sends: lhs.sends + rhs.sends,
            activeSeconds: lhs.activeSeconds + rhs.activeSeconds
        )
    }

    public static func += (lhs: inout ActivityTotals, rhs: ActivityTotals) {
        lhs = lhs + rhs
    }
}
