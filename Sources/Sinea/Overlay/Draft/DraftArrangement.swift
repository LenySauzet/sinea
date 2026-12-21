import Foundation
import SineaCore

enum DraftItem: Identifiable, Equatable {
    case segment(DraftSegment)
    case composing(String, index: Int, settled: Int, steady: Int, spaced: Bool)
    case caret(spaced: Bool)
    case completion(String)

    var id: String {
        switch self {
        case .segment(let segment): segment.id
        case .composing(_, let index, _, _, _): "composing-\(index)"
        case .caret: "caret"
        case .completion: "completion"
        }
    }
}

struct DraftArrangement {
    let segments: [DraftSegment]
    let selectionFocus: Int?
    let items: [DraftItem]

    init(typing: TypingState) {
        let draft = typing.draft
        let segments = DraftSegment.segments(of: draft.text)
        let focus = Self.selectionFocus(of: draft.selection, preferring: typing.selectionFocus, isComposing: typing.composing != nil)
        let caret = Self.insertionPoint(at: draft.selection.lowerBound, in: segments)
        var items = segments.map(DraftItem.segment)
        var insertion: [DraftItem] = []
        if let composing = typing.composing {
            insertion += Self.composingItems(
                composing, settled: typing.composingSettled, steady: typing.composingSteady, followsSpace: caret.isSpaced)
        }
        if draft.selection.isEmpty, typing.composing != nil || !Self.isInsideWord(draft.caret, in: segments) {
            insertion.append(.caret(spaced: typing.composing == nil && caret.isSpaced))
            if let completion = typing.completion, typing.composing == nil {
                insertion.append(.completion(completion.remainder))
            }
        }
        items.insert(contentsOf: insertion, at: caret.index)
        if let focus, !Self.isInsideWord(focus, in: segments) {
            let point = Self.insertionPoint(at: focus, in: segments)
            items.insert(.caret(spaced: point.isSpaced), at: point.index)
        }
        self.segments = segments
        self.selectionFocus = focus
        self.items = items
    }

    private static func selectionFocus(of selection: Range<Int>, preferring preferred: Int?, isComposing: Bool) -> Int? {
        guard !selection.isEmpty, !isComposing else { return nil }
        if let preferred, preferred == selection.lowerBound || preferred == selection.upperBound { return preferred }
        return selection.upperBound
    }

    private static func insertionPoint(at offset: Int, in segments: [DraftSegment]) -> (index: Int, isSpaced: Bool) {
        let index = segments.firstIndex { $0.range.lowerBound >= offset } ?? segments.count
        let previous = index > 0 ? segments[index - 1] : nil
        return (index, offset > (previous?.range.upperBound ?? 0) && previous?.kind != .lineBreak)
    }

    private static func isInsideWord(_ offset: Int, in segments: [DraftSegment]) -> Bool {
        segments.contains { $0.kind != .lineBreak && $0.range.lowerBound < offset && offset < $0.range.upperBound }
    }

    private static func composingItems(_ composing: String, settled: Int, steady: Int, followsSpace: Bool) -> [DraftItem] {
        let leading = composing.prefix { $0 == " " }.count
        let settled = max(settled - leading, 0)
        let steady = max(steady - leading, 0)
        var items: [DraftItem] = []
        var offset = 0
        let words = composing.trimmingCharacters(in: .whitespaces).split(separator: " ", omittingEmptySubsequences: false)
        for (index, word) in words.enumerated() {
            defer { offset += word.count + 1 }
            guard !word.isEmpty else { continue }
            items.append(
                .composing(
                    String(word),
                    index: index,
                    settled: settled - offset,
                    steady: steady - offset,
                    spaced: index > 0 || composing.first == " " || followsSpace
                ))
        }
        return items
    }
}
