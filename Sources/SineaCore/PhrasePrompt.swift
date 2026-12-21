public struct PhrasePrompt: Sendable, Equatable {
    public let sentence: String?
    public let position: Int
    public let completed: Int
    public let total: Int
    public let strokes: Int
    public let looksIncomplete: Bool

    public var isFinished: Bool { sentence == nil }
    public var isTraced: Bool { strokes > 0 }
    public var canGoBack: Bool { position > 0 }
    public var number: Int { min(completed + 1, total) }
    public var progress: Double { total == 0 ? 1 : Double(completed) / Double(total) }
}
