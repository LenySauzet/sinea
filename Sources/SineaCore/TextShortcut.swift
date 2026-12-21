public struct TextShortcut: Sendable, Codable, Hashable, Identifiable {
    public var trigger: String
    public var expansion: String

    public var id: String { trigger }

    public init(trigger: String, expansion: String) {
        self.trigger = trigger
        self.expansion = expansion
    }
}
