import AppKit

enum TextAdvance {
    static func offset(to count: Int, in text: String) -> CGFloat {
        CTLineGetOffsetForStringIndex(line(of: text), String(text.prefix(count)).utf16.count, nil)
    }

    static func offsets(in text: String) -> [CGFloat] {
        let line = line(of: text)
        var index = 0
        var offsets = [CTLineGetOffsetForStringIndex(line, index, nil)]
        for character in text {
            index += character.utf16.count
            offsets.append(CTLineGetOffsetForStringIndex(line, index, nil))
        }
        return offsets
    }

    private static func line(of text: String) -> CTLine {
        CTLineCreateWithAttributedString(
            NSAttributedString(string: text, attributes: [.font: NSFont.systemFont(ofSize: Metrics.draftFontSize)]))
    }
}
