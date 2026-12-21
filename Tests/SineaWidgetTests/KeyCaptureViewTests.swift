import AppKit
import SineaCore
import Testing

@testable import Sinea

struct KeyCaptureViewTests {
    private final class Recorder: KeyCaptureHandler {
        var commands: [KeyCommand] = []
        var inserted: [String] = []
        var composed: [String?] = []

        func handle(_ command: KeyCommand) { commands.append(command) }
        func insert(_ text: String) { inserted.append(text) }
        func compose(_ text: String?) { composed.append(text) }
    }

    private let recorder = Recorder()
    private let view = KeyCaptureView(content: NSView())

    init() {
        view.handler = recorder
    }

    private var editActions: [TextAction] {
        recorder.commands.compactMap { if case .edit(let action) = $0 { action } else { nil } }
    }

    @Test func mapsMovementSelectorsToTextActions() {
        view.doCommand(by: #selector(NSResponder.moveWordLeftAndModifySelection(_:)))
        view.doCommand(by: #selector(NSResponder.moveToEndOfLine(_:)))
        view.doCommand(by: #selector(NSResponder.moveUp(_:)))
        #expect(
            editActions == [
                .move(.word, forward: false, extending: true),
                .move(.line, forward: true, extending: false),
                .move(.verticalLine, forward: false, extending: false),
            ])
    }

    @Test func mapsDeletionSelectorsToTextActions() {
        view.doCommand(by: #selector(NSResponder.deleteBackward(_:)))
        view.doCommand(by: #selector(NSResponder.deleteWordForward(_:)))
        view.doCommand(by: #selector(NSResponder.selectAll(_:)))
        #expect(editActions == [.delete(.character, forward: false), .delete(.word, forward: true), .selectAll])
    }

    @Test func ignoresUnknownSelectors() {
        view.doCommand(by: #selector(NSResponder.insertTab(_:)))
        #expect(recorder.commands.isEmpty)
    }

    @Test func forwardsMarkedTextThenCommitsIt() {
        view.setMarkedText("é", selectedRange: NSRange(location: 1, length: 0), replacementRange: NSRange(location: NSNotFound, length: 0))
        #expect(view.hasMarkedText())
        #expect(view.markedRange() == NSRange(location: 0, length: 1))
        view.insertText(NSAttributedString(string: "è"), replacementRange: NSRange(location: NSNotFound, length: 0))
        #expect(!view.hasMarkedText())
        #expect(recorder.composed == ["é", nil])
        #expect(recorder.inserted == ["è"])
    }
}
