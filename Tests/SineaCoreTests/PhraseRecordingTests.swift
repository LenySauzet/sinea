import SineaCore
import Testing

struct PhraseRecordingTests {
    private let stroke = TimedStroke(points: [Point(0, 0), Point(1, 0)], times: [0, 0.1])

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
        recording.add(stroke)
        let first = recording.record(language: .french, layout: .azerty)
        recording.advance()
        let movedBack = recording.goBack()
        #expect(movedBack)
        recording.add(stroke)
        let again = recording.record(language: .french, layout: .azerty)
        #expect(first?.id == again?.id)
        #expect(again?.sentence == "un")
    }

    @Test func flagsATraceThatStopsHalfway() {
        var recording = PhraseRecording(sentences: ["je me réjouis que tu sois venue"], queue: [0])
        recording.add(stroke)
        recording.judge(["je", "me", "réjouis", "que"], strokeCount: 1)
        #expect(recording.prompt.looksIncomplete)
        recording.judge(["je", "me", "réjouis", "que", "tu", "sois", "venu"], strokeCount: 1)
        #expect(!recording.prompt.looksIncomplete)
    }

    @Test func ignoresAJudgementAboutOlderStrokes() {
        var recording = PhraseRecording(sentences: ["je me réjouis que tu sois venue"], queue: [0])
        recording.add(stroke)
        recording.add(stroke)
        recording.judge(["je"], strokeCount: 1)
        #expect(!recording.prompt.looksIncomplete)
    }
}
