import AppKit
import Carbon.HIToolbox
import SineaCore

final class KeyCaptureView: NSView {
    weak var handler: (any KeyCaptureHandler)?

    private var markedText = ""

    init(content: NSView) {
        super.init(frame: .zero)
        content.translatesAutoresizingMaskIntoConstraints = false
        addSubview(content)
        NSLayoutConstraint.activate([
            content.leadingAnchor.constraint(equalTo: leadingAnchor),
            content.trailingAnchor.constraint(equalTo: trailingAnchor),
            content.topAnchor.constraint(equalTo: topAnchor),
            content.bottomAnchor.constraint(equalTo: bottomAnchor),
        ])
    }

    required init?(coder: NSCoder) { nil }

    override var acceptsFirstResponder: Bool { true }

    override func keyDown(with event: NSEvent) {
        let modifiers = event.modifierFlags.intersection([.command, .control, .option, .shift])
        switch Int(event.keyCode) {
        case kVK_Space where modifiers.isEmpty && !hasMarkedText():
            if !event.isARepeat { handler?.handle(.space) }
        case kVK_Return, kVK_ANSI_KeypadEnter:
            handler?.handle(modifiers == .shift ? .newline : modifiers == .option ? .confirmOriginal : .confirm)
        case kVK_Escape:
            handler?.handle(.dismiss)
        case kVK_Tab:
            handler?.handle(.cycleSuggestion(backward: modifiers.contains(.shift)))
        default:
            interpretKeyEvents([event])
        }
    }

    override func performKeyEquivalent(with event: NSEvent) -> Bool {
        let modifiers = event.modifierFlags.intersection([.command, .control, .option, .shift])
        guard event.type == .keyDown, modifiers.contains(.command) else { return super.performKeyEquivalent(with: event) }
        let command: KeyCommand? =
            switch (event.charactersIgnoringModifiers?.lowercased(), modifiers.contains(.shift)) {
            case ("z", false): .undo
            case ("z", true): .redo
            case ("a", false): .edit(.selectAll)
            case ("c", false): .copy
            case ("x", false): .cut
            case ("v", false): .paste
            case ("w", false): .dismiss
            default: nil
            }
        guard let command else { return super.performKeyEquivalent(with: event) }
        handler?.handle(command)
        return true
    }

    override func doCommand(by selector: Selector) {
        guard let action = Self.actions[NSStringFromSelector(selector)] else { return }
        handler?.handle(.edit(action))
    }

    private static let actions: [String: TextAction] = {
        var actions: [String: TextAction] = [
            "selectAll:": .selectAll,
            "deleteBackward:": .delete(.character, forward: false),
            "deleteBackwardByDecomposingPreviousCharacter:": .delete(.character, forward: false),
            "deleteForward:": .delete(.character, forward: true),
            "deleteWordBackward:": .delete(.word, forward: false),
            "deleteWordForward:": .delete(.word, forward: true),
            "deleteToBeginningOfLine:": .delete(.line, forward: false),
            "deleteToEndOfLine:": .delete(.line, forward: true),
            "deleteToBeginningOfParagraph:": .delete(.paragraph, forward: false),
            "deleteToEndOfParagraph:": .delete(.paragraph, forward: true),
        ]
        let moves: [(String, TextMotion, Bool)] = [
            ("moveLeft", .character, false), ("moveRight", .character, true),
            ("moveBackward", .character, false), ("moveForward", .character, true),
            ("moveWordLeft", .word, false), ("moveWordRight", .word, true),
            ("moveWordBackward", .word, false), ("moveWordForward", .word, true),
            ("moveToBeginningOfLine", .line, false), ("moveToEndOfLine", .line, true),
            ("moveToLeftEndOfLine", .line, false), ("moveToRightEndOfLine", .line, true),
            ("moveUp", .verticalLine, false), ("moveDown", .verticalLine, true),
            ("moveToBeginningOfParagraph", .paragraph, false), ("moveToEndOfParagraph", .paragraph, true),
            ("moveParagraphBackward", .paragraph, false), ("moveParagraphForward", .paragraph, true),
            ("moveToBeginningOfDocument", .document, false), ("moveToEndOfDocument", .document, true),
            ("pageUp", .document, false), ("pageDown", .document, true),
            ("scrollToBeginningOfDocument", .document, false), ("scrollToEndOfDocument", .document, true),
        ]
        for (name, motion, forward) in moves {
            actions[name + ":"] = .move(motion, forward: forward, extending: false)
            actions[name + "AndModifySelection:"] = .move(motion, forward: forward, extending: true)
        }
        return actions
    }()
}

extension KeyCaptureView: NSTextInputClient {
    func insertText(_ string: Any, replacementRange: NSRange) {
        markedText = ""
        handler?.compose(nil)
        handler?.insert(Self.plain(string))
    }

    func setMarkedText(_ string: Any, selectedRange: NSRange, replacementRange: NSRange) {
        markedText = Self.plain(string)
        handler?.compose(markedText.isEmpty ? nil : markedText)
    }

    func unmarkText() {
        markedText = ""
        handler?.compose(nil)
    }

    func selectedRange() -> NSRange {
        NSRange(location: NSNotFound, length: 0)
    }

    func markedRange() -> NSRange {
        hasMarkedText() ? NSRange(location: 0, length: (markedText as NSString).length) : NSRange(location: NSNotFound, length: 0)
    }

    func hasMarkedText() -> Bool {
        !markedText.isEmpty
    }

    func attributedSubstring(forProposedRange range: NSRange, actualRange: NSRangePointer?) -> NSAttributedString? {
        nil
    }

    func validAttributesForMarkedText() -> [NSAttributedString.Key] {
        []
    }

    func firstRect(forCharacterRange range: NSRange, actualRange: NSRangePointer?) -> NSRect {
        window?.convertToScreen(convert(bounds, to: nil)) ?? .zero
    }

    func characterIndex(for point: NSPoint) -> Int {
        NSNotFound
    }

    private static func plain(_ string: Any) -> String {
        (string as? NSAttributedString)?.string ?? string as? String ?? ""
    }
}
