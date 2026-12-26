import Foundation

public struct PhraseRecording: Sendable {
    private let sentences: [String]
    private let queue: [Int]
    public private(set) var position = 0
    public private(set) var stroke: TimedStroke?
    public private(set) var attempt = 0
    public private(set) var isReading = false
    public private(set) var verdict: PracticeVerdict?
    private var saved: [Int: UUID] = [:]

    public init(sentences: [String], queue: [Int]) {
        self.sentences = sentences
        self.queue = queue
    }

    public static func queue(for sentences: [String], recorded: Set<String>, lastPracticed: String?) -> [Int] {
        let missing = sentences.indices.filter { !recorded.contains(sentences[$0]) }
        guard missing.isEmpty else { return missing }
        let next = lastPracticed.flatMap { sentences.firstIndex(of: $0) }.map { $0 + 1 } ?? 0
        return Array((next < sentences.count ? next : 0)..<sentences.count)
    }

    public var sentence: String? {
        position < queue.count ? sentences[queue[position]] : nil
    }

    public var prompt: PhrasePrompt {
        PhrasePrompt(
            sentence: sentence, position: position, completed: sentences.count - queue.count + position, total: sentences.count,
            isTraced: stroke != nil, isReading: isReading, verdict: verdict)
    }

    public mutating func add(_ stroke: TimedStroke, reads: Bool) {
        self.stroke = stroke
        attempt += 1
        isReading = reads
        verdict = nil
    }

    public mutating func discardAttempt() {
        stroke = nil
        attempt += 1
        isReading = false
        verdict = nil
    }

    public mutating func judge(_ reading: [String], attempt: Int) -> PracticeVerdict? {
        guard attempt == self.attempt, let sentence, let stroke else { return nil }
        let seconds = Double((stroke.times.last ?? 0) - (stroke.times.first ?? 0))
        let verdict = PracticeVerdict(sentence: sentence, reading: reading, seconds: seconds)
        self.verdict = verdict
        isReading = false
        return verdict
    }

    public mutating func record(language: Language, layout: LayoutID) -> PhraseRecord? {
        guard let sentence, let stroke else { return nil }
        let id = saved[position] ?? UUID()
        saved[position] = id
        return PhraseRecord(id: id, language: language, layout: layout, sentence: sentence, strokes: [stroke])
    }

    public mutating func advance() {
        position = min(position + 1, queue.count)
        discardAttempt()
    }

    public mutating func goBack() -> Bool {
        guard position > 0 else { return false }
        position -= 1
        discardAttempt()
        return true
    }
}
