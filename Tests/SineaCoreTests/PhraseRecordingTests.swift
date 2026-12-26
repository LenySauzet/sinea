import SineaCore
import Testing

struct PhraseRecordingTests {
    private let stroke = TimedStroke(points: [Point(0, 0), Point(1, 0)], times: [0, 3])

    @Test func walksThroughTheQueueAndFinishes() {
        var recording = PhraseRecording(sentences: ["un", "deux", "trois"], queue: [0, 2])
        #expect(recording.prompt.sentence == "un")
        recording.advance()
        #expect(recording.prompt.sentence == "trois")
        #expect(recording.prompt.number == 3)
        #expect(recording.prompt.progress == 2.0 / 3)
        recording.advance()
        #expect(recording.prompt.isFinished)
        let record = recording.record(language: .french, layout: .azerty)
        #expect(record == nil)
    }

    @Test func retracingAPreviousSentenceReplacesItsRecording() {
        var recording = PhraseRecording(sentences: ["un", "deux"], queue: [0, 1])
        recording.add(stroke, reads: false)
        let first = recording.record(language: .french, layout: .azerty)
        recording.advance()
        let movedBack = recording.goBack()
        #expect(movedBack)
        recording.add(stroke, reads: false)
        let again = recording.record(language: .french, layout: .azerty)
        #expect(first?.id == again?.id)
        #expect(again?.sentence == "un")
    }

    @Test func aNewTraceReplacesTheAttempt() {
        var recording = PhraseRecording(sentences: ["on se voit demain"], queue: [0])
        recording.add(stroke, reads: true)
        _ = recording.judge(["on", "se", "voit"], attempt: recording.attempt)
        let longer = TimedStroke(points: [Point(0, 0), Point(2, 0)], times: [0, 4])
        recording.add(longer, reads: true)
        #expect(recording.prompt.verdict == nil)
        #expect(recording.prompt.isReading)
        #expect(recording.record(language: .french, layout: .azerty)?.strokes == [longer])
    }

    @Test func judgesTheReadingOfTheCurrentAttempt() {
        var recording = PhraseRecording(sentences: ["je me réjouis que tu sois venue"], queue: [0])
        recording.add(stroke, reads: true)
        let verdict = recording.judge(["je", "me", "réjouis", "que", "tu", "sois", "venu"], attempt: recording.attempt)
        #expect(verdict?.matched == 6)
        #expect(verdict?.seconds == 3)
        #expect(recording.prompt.verdict == verdict)
        #expect(!recording.prompt.isReading)
    }

    @Test func ignoresAReadingOfAnOlderAttempt() {
        var recording = PhraseRecording(sentences: ["je me réjouis que tu sois venue"], queue: [0])
        recording.add(stroke, reads: true)
        let older = recording.attempt
        recording.add(stroke, reads: true)
        #expect(recording.judge(["je"], attempt: older) == nil)
        recording.discardAttempt()
        #expect(recording.judge(["je"], attempt: recording.attempt) == nil)
        #expect(!recording.prompt.isTraced)
    }

    @Test func queuesTheSentencesNotRecordedYetFirst() {
        let sentences = ["un", "deux", "trois"]
        #expect(PhraseRecording.queue(for: sentences, recorded: ["deux"], lastPracticed: "un") == [0, 2])
    }

    @Test func onceEverySentenceIsRecordedResumesAfterTheLastOnePractised() {
        let sentences = ["un", "deux", "trois"]
        let all = Set(sentences)
        #expect(PhraseRecording.queue(for: sentences, recorded: all, lastPracticed: "un") == [1, 2])
        #expect(PhraseRecording.queue(for: sentences, recorded: all, lastPracticed: "trois") == [0, 1, 2])
        #expect(PhraseRecording.queue(for: sentences, recorded: all, lastPracticed: nil) == [0, 1, 2])
    }
}
