import Foundation

struct AvailableUpdate: Equatable {
    static let highlightLimit = 3

    let version: String
    let highlights: [String]

    init(version: String, highlights: [String] = []) {
        self.version = version
        self.highlights = highlights
    }

    init(version: String, notes: String?, format: String?) {
        self.init(version: version, highlights: notes.map { Self.highlights(from: $0, format: format) } ?? [])
    }

    static func highlights(from notes: String, format: String?) -> [String] {
        let lines: [String]
        switch format {
        case "plain-text":
            lines = notes.components(separatedBy: .newlines)
        case "markdown":
            lines = notes.components(separatedBy: .newlines).filter { !$0.trimmingCharacters(in: .whitespaces).hasPrefix("#") }.map {
                $0.trimmingCharacters(in: .whitespaces).replacing(/^[-*+]\s+/, with: "").replacing(/[*_`]/, with: "")
            }
        default:
            let items = notes.matches(of: /(?is)<li[^>]*>(.*?)<\/li>/).map { String($0.output.1) }
            let blocks = items.isEmpty ? notes.matches(of: /(?is)<p[^>]*>(.*?)<\/p>/).map { String($0.output.1) } : items
            lines = (blocks.isEmpty ? [notes] : blocks).map(plainText(fromHTML:))
        }
        return Array(
            lines.map { $0.split(whereSeparator: \.isWhitespace).joined(separator: " ") }.filter { !$0.isEmpty }.prefix(highlightLimit))
    }

    private static func plainText(fromHTML html: String) -> String {
        let entities = ["&nbsp;": " ", "&lt;": "<", "&gt;": ">", "&quot;": "\"", "&#39;": "’", "&rsquo;": "’", "&amp;": "&"]
        return entities.reduce(html.replacing(/<[^>]+>/, with: " ")) { text, entity in
            text.replacingOccurrences(of: entity.key, with: entity.value)
        }
    }
}
