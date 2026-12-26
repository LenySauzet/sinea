import Foundation
import SineaCore
import SineaFlow

extension TypingSession {
    enum RecordingStep {
        case saved
        case skipped
        case finished
    }

    nonisolated static func promptsURL(for language: Language) -> URL? {
        Bundle.main.url(forResource: language.rawValue, withExtension: "txt", subdirectory: "Phrases")
    }

    var isRecordingPhrases: Bool {
        recording != nil
    }

    func startRecordingPhrases() async {
        let (sentences, recorded) = await Self.prompts(for: state.language, recordedIn: phrases)
        guard !sentences.isEmpty else { return }
        if state.draft.isBlank, !state.draft.isEmpty { state.draft.clear() }
        let missing = sentences.indices.filter { !recorded.contains(sentences[$0]) }
        recording = PhraseRecording(sentences: sentences, queue: missing.isEmpty ? Array(sentences.indices) : missing)
    }

    func stopRecordingPhrases() {
        recording = nil
    }

    func commitRecordedPhrase() -> RecordingStep? {
        guard var current = recording else { return nil }
        guard current.sentence != nil else { return .finished }
        let step: RecordingStep
        if settings.learnsFromWriting, let record = current.record(language: state.language, layout: state.layout.id) {
            phrases.write(record)
            step = .saved
            haptics.play(.structure)
        } else {
            step = .skipped
            haptics.play(.step)
        }
        current.advance()
        recording = current
        return step
    }

    func returnToPreviousPhrase() {
        guard var current = recording, current.goBack() else { return }
        recording = current
        haptics.play(.step)
    }

    func discardRecordedStrokes() {
        recording?.discardAttempt()
        haptics.play(.removal)
    }

    func recordStroke(_ stroke: TimedStroke) {
        let recognizer = decoders.flowRecognizer(for: state.language, layout: state.layout.id)
        recording?.add(stroke, reads: recognizer != nil)
        guard let recognizer, let attempt = recording?.attempt else { return }
        Task {
            let reading = await Self.read([stroke.points], with: recognizer)
            guard let verdict = self.recording?.judge(reading, attempt: attempt) else { return }
            practice.record(verdict.attempt(at: .now))
            if verdict.isPerfect { haptics.play(.word) }
        }
    }

    @concurrent
    private nonisolated static func prompts(for language: Language, recordedIn journal: Journal) async -> (
        sentences: [String], recorded: Set<String>
    ) {
        guard
            let url = promptsURL(for: language),
            let list = try? String(contentsOf: url, encoding: .utf8)
        else { return ([], []) }
        let sentences = list.split(whereSeparator: \.isNewline).map(String.init)
        return (sentences, Set(PhraseRecord.all(in: await journal.text()).map(\.sentence)))
    }

    @concurrent
    private nonisolated static func read(_ strokes: [[Point]], with recognizer: FlowRecognizer) async -> [String] {
        ((try? recognizer.read(strokes, before: [], finishing: true)) ?? .empty).best
    }
}
