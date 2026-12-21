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
}
