import Foundation

public struct PhraseRecording: Sendable {
    private static let incompleteMismatch = 0.3

    private let sentences: [String]
    private let queue: [Int]
    public private(set) var position = 0
    public private(set) var strokes: [TimedStroke] = []
    public private(set) var looksIncomplete = false
    private var saved: [Int: UUID] = [:]

    public init(sentences: [String], queue: [Int]) {
        self.sentences = sentences
        self.queue = queue
    }

    public var sentence: String? {
        position < queue.count ? sentences[queue[position]] : nil
    }

    public var prompt: PhrasePrompt {
        PhrasePrompt(
            sentence: sentence, position: position, completed: sentences.count - queue.count + position, total: sentences.count,
            strokes: strokes.count, looksIncomplete: looksIncomplete)
    }

    public mutating func add(_ stroke: TimedStroke) {
        strokes.append(stroke)
        looksIncomplete = false
    }

    public mutating func discardStrokes() {
        strokes = []
        looksIncomplete = false
    }

    public mutating func judge(_ reading: [String], strokeCount: Int) {
        guard strokeCount == strokes.count, let sentence else { return }
        looksIncomplete = FlowConfirmation.mismatch(between: reading, and: LanguageModel.tokens(in: sentence)) > Self.incompleteMismatch
    }

    public mutating func record(language: Language, layout: LayoutID) -> PhraseRecord? {
        guard let sentence, !strokes.isEmpty else { return nil }
        let id = saved[position] ?? UUID()
        saved[position] = id
        return PhraseRecord(id: id, language: language, layout: layout, sentence: sentence, strokes: strokes)
    }

    public mutating func advance() {
        position = min(position + 1, queue.count)
        discardStrokes()
    }

    public mutating func goBack() -> Bool {
        guard position > 0 else { return false }
        position -= 1
        discardStrokes()
        return true
    }
}
