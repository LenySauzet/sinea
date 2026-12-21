import CoreGraphics
import Foundation
import SineaCore
import Testing

@testable import Sinea

@Suite(.enabled(if: WidgetStage.output != nil))
struct WidgetScenes {
    @Test func scrollsWhenTheTextOverflows() async {
        let stage = WidgetStage(height: 330)
        await stage.open()
        var text = ""
        for word in WidgetStage.words + WidgetStage.words {
            text += (text.isEmpty ? "" : " ") + word
            stage.typing.draft = Draft(text: text)
            await stage.settle(.milliseconds(60))
        }
        await stage.settle()
        stage.still("overflow")
    }

    @Test func showsASelection() async {
        let stage = WidgetStage()
        await stage.open()
        var draft = Draft(text: WidgetStage.words.prefix(16).joined(separator: " "))
        draft.select(42..<75)
        stage.typing.draft = draft
        await stage.settle()
        stage.still("selection")
    }

    @Test func wrapsWhileTracing() async {
        let stage = WidgetStage()
        await stage.open()
        stage.typing.draft = Draft(text: "Je pensais à autre chose mais ça")
        await stage.settle(.milliseconds(300))
        let phrase = " me va finalement merci beaucoup pour ton aide"
        var shown = ""
        for word in phrase.split(separator: " ") {
            shown += " " + word
            if word == "beaucoup" {
                await stage.film("tracing-wrap", duration: .milliseconds(400)) {
                    stage.typing.composing = shown
                    stage.typing.composingSettled = shown.count - word.count - 1
                }
            } else {
                stage.typing.composing = shown
                stage.typing.composingSettled = shown.count - word.count - 1
                await stage.settle(.milliseconds(200))
            }
        }
    }

    @Test func morphsSuggestionsAndCompletes() async {
        let stage = WidgetStage()
        await stage.open()
        stage.typing.draft = Draft(text: "Je cueille une pomm")
        stage.typing.suggestions = ["pomme", "pomm", "pommes"]
        stage.typing.completion = Completion(typed: "pomm", word: "pomme")
        await stage.settle()
        await stage.film("suggestion-morph", duration: .milliseconds(360), every: .milliseconds(30)) {
            stage.typing.draft = Draft(text: "Je cueille une pommi")
            stage.typing.suggestions = ["pommier", "pommi", "pommiers"]
            stage.typing.completion = Completion(typed: "pommi", word: "pommier")
        }
    }

    @Test func glidesTheCaret() async {
        let stage = WidgetStage()
        await stage.open()
        stage.typing.draft = Draft(text: WidgetStage.words.prefix(16).joined(separator: " "))
        await stage.settle(.milliseconds(400))
        await stage.film("glide", duration: .milliseconds(1200), every: .milliseconds(100)) {
            stage.typing.caretGlide = CaretGlide()
            Task { @MainActor in
                for step in 1...10 {
                    try? await Task.sleep(for: .milliseconds(90))
                    stage.typing.caretGlide?.travel = CGSize(width: -Double(step) * 14, height: -Double(step) * 2.6)
                }
            }
        }
    }

    @Test func placesTheCaretAtALineStart() async {
        let stage = WidgetStage()
        await stage.open()
        let text = WidgetStage.words.prefix(16).joined(separator: " ")
        var draft = Draft(text: text)
        let start = text.distance(from: text.startIndex, to: text.range(of: "beaucoup")!.lowerBound)
        draft.moveCaret(to: start)
        stage.typing.draft = draft
        await stage.settle(.milliseconds(400))
        stage.still("line-start")
        stage.typing.caretGlide = CaretGlide(travel: CGSize(width: 0, height: 0))
        await stage.settle(.milliseconds(300))
        stage.typing.caretGlide?.travel = CGSize(width: 200, height: -40)
        await stage.settle(.milliseconds(300))
        stage.typing.draft.moveCaret(to: start)
        await stage.settle(.milliseconds(300))
        stage.still("line-start-ghost")
    }
}
