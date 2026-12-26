import Foundation
import SineaCore

nonisolated struct PracticeProgress: Equatable, Sendable {
    static let defaultSecondsPerSentence = 24.0
    static let readingSeconds = 6.0
    static let minimumMeasuredSentences = 5

    static let placeholder = PracticeProgress(total: 1, records: [])

    let total: Int
    let done: Int
    let recordings: Int
    let secondsPerSentence: Double

    init(total: Int, records: [PhraseRecord]) {
        self.total = total
        done = min(Set(records.map(\.sentence)).count, total)
        recordings = records.count
        let traced = records.map { record in record.strokes.reduce(0) { $0 + Double($1.times.last ?? 0) } }
        secondsPerSentence =
            traced.count >= Self.minimumMeasuredSentences
            ? traced.reduce(0, +) / Double(traced.count) + Self.readingSeconds : Self.defaultSecondsPerSentence
    }

    var remaining: Int {
        max(total - done, 0)
    }

    var fraction: Double {
        total == 0 ? 0 : Double(done) / Double(total)
    }

    var isComplete: Bool {
        total > 0 && done >= total
    }

    var headline: String {
        "\(DisplayFormat.count(done)) of \(DisplayFormat.count(total)) sentences traced"
    }

    var timeLeft: String {
        let pace = recordings >= Self.minimumMeasuredSentences ? " at your pace" : ""
        return "About \(DisplayFormat.duration(seconds: Double(remaining) * secondsPerSentence)) left\(pace)."
    }

    @concurrent
    static func load(from journal: Journal, prompts: URL?) async -> PracticeProgress {
        let total = prompts.flatMap { try? String(contentsOf: $0, encoding: .utf8) }?.split(whereSeparator: \.isNewline).count ?? 0
        return PracticeProgress(total: total, records: PhraseRecord.all(in: await journal.text()))
    }
}
