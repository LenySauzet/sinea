public enum Language: String, Sendable, Codable, CaseIterable {
    case french = "fr"
    case english = "en"

    public var defaultLayout: LayoutID {
        switch self {
        case .french: .azerty
        case .english: .qwerty
        }
    }

    public var elisions: Set<String> {
        switch self {
        case .french: ["c'", "d'", "j'", "l'", "m'", "n'", "s'", "t'", "qu'", "jusqu'", "lorsqu'", "puisqu'", "quelqu'"]
        case .english: []
        }
    }
}
