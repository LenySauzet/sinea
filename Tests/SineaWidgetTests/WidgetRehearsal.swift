import SineaCore
import Testing

@testable import Sinea

@Suite(.enabled(if: WidgetStage.output != nil))
struct WidgetRehearsal {
    @Test func growsLineByLine() async {
        let stage = WidgetStage()
        await stage.open()
        var text = ""
        for (index, word) in WidgetStage.words.enumerated() {
            text += (text.isEmpty ? "" : " ") + word
            if [10, 11, 21].contains(index) {
                await stage.film("grow-\(index)") { stage.typing.draft = Draft(text: text) }
            } else {
                stage.typing.draft = Draft(text: text)
                await stage.settle(.milliseconds(250))
            }
        }
        stage.still("grown")
    }

    @Test func practisesASentence() async {
        let sentence = "tu peux m’envoyer le document avant midi"
        let stroke = TimedStroke(points: [Point(0, 0), Point(1, 0)], times: [0, 7.4])
        let stage = WidgetStage()
        await stage.open()
        var recording = PhraseRecording(sentences: Array(repeating: sentence, count: 461), queue: Array(36..<461))
        stage.typing.phrasePrompt = recording.prompt
        await stage.settle()
        stage.still("practice-ready")
        recording.add(stroke, reads: true)
        _ = recording.judge(["tu", "peux", "m'envoyer", "le", "document", "avant", "midi"], attempt: recording.attempt)
        await stage.film("practice-perfect") { stage.typing.phrasePrompt = recording.prompt }
        await stage.settle()
        stage.still("practice-perfect-settled")
        recording.add(stroke, reads: true)
        _ = recording.judge(["tu", "peux", "m'envoyer", "les", "document", "midi"], attempt: recording.attempt)
        await stage.film("practice-partial") { stage.typing.phrasePrompt = recording.prompt }
        await stage.settle()
        stage.still("practice-partial-settled")
    }
}
