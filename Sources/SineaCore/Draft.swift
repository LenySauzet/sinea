public struct Draft: Sendable, Equatable {
    private struct Snapshot: Sendable, Equatable {
        let text: String
        let selection: Range<Int>
    }

    private static let historyLimit = 200

    public private(set) var text: String
    public private(set) var selection: Range<Int>
    public private(set) var revision = 0
    private var undoStack: [Snapshot] = []
    private var redoStack: [Snapshot] = []

    public init(text: String = "") {
        self.text = text
        selection = text.count..<text.count
    }

    public var isEmpty: Bool { text.isEmpty }

    public var isBlank: Bool { text.allSatisfy(\.isWhitespace) }

    public var caret: Int { selection.upperBound }

    public var isCaretAtEnd: Bool { selection.isEmpty && caret == text.count }

    public var textBeforeSelection: String { String(text.prefix(selection.lowerBound)) }

    public var textAfterSelection: String { String(text.dropFirst(selection.upperBound)) }

    public var selectedText: String { String(text.dropFirst(selection.lowerBound).prefix(selection.count)) }

    public mutating func apply(_ edit: TextEdit) {
        let deleted = min(edit.deleting, selection.lowerBound)
        guard deleted > 0 || !selection.isEmpty || !edit.inserting.isEmpty else { return }
        record()
        let start = selection.lowerBound - deleted
        text = String(text.prefix(start)) + edit.inserting + textAfterSelection
        let caret = start + edit.inserting.count
        selection = caret..<caret
    }

    public mutating func deleteBackward(_ count: Int = 1) {
        apply(TextEdit(deleting: selection.isEmpty ? count : 0, inserting: ""))
    }

    public mutating func delete(_ range: Range<Int>) {
        select(range)
        apply(TextEdit(inserting: ""))
    }

    public mutating func replaceAll(with newText: String) {
        guard newText != text else { return }
        record()
        text = newText
        selection = newText.count..<newText.count
    }

    public mutating func clear() {
        replaceAll(with: "")
    }

    public mutating func select(_ range: Range<Int>) {
        let lower = min(max(range.lowerBound, 0), text.count)
        let bounded = lower..<min(max(range.upperBound, lower), text.count)
        guard bounded != selection else { return }
        selection = bounded
        revision += 1
    }

    public mutating func moveCaret(to offset: Int) {
        select(offset..<offset)
    }

    @discardableResult
    public mutating func undo() -> Bool {
        guard let previous = undoStack.popLast() else { return false }
        redoStack.append(snapshot)
        restore(previous)
        return true
    }

    @discardableResult
    public mutating func redo() -> Bool {
        guard let next = redoStack.popLast() else { return false }
        undoStack.append(snapshot)
        restore(next)
        return true
    }

    private var snapshot: Snapshot {
        Snapshot(text: text, selection: selection)
    }

    private mutating func record() {
        undoStack.append(snapshot)
        if undoStack.count > Self.historyLimit { undoStack.removeFirst() }
        redoStack.removeAll()
        revision += 1
    }

    private mutating func restore(_ snapshot: Snapshot) {
        text = snapshot.text
        selection = snapshot.selection
        revision += 1
    }
}
