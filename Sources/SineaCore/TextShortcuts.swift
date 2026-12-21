public struct TextShortcuts: Sendable {
    private let expansions: [String: String]

    public init(_ shortcuts: [TextShortcut]) {
        expansions = Dictionary(
            shortcuts.map { ($0.trigger.lowercased(), $0.expansion) },
            uniquingKeysWith: { first, _ in first }
        )
    }

    public func expansion(for word: String) -> String? {
        expansions[word.lowercased()]
    }

    public func expansionEdit(endingAt text: String) -> TextEdit? {
        let token = text.reversed().prefix { !$0.isWhitespace }
        guard !token.isEmpty, let expansion = expansion(for: String(token.reversed())) else { return nil }
        return TextEdit(deleting: token.count, inserting: expansion)
    }
}
