public struct Key: Sendable, Hashable, Identifiable {
    public enum Role: Sendable, Hashable {
        case letter(Character)
        case symbol(Character)
        case space
        case backspace
        case shift
        case newline
    }

    public let id: Int
    public let role: Role
    public let origin: Point
    public let width: Float

    public var center: Point { origin + Point(width / 2, 0.5) }

    public var letter: Character? {
        if case .letter(let character) = role { character } else { nil }
    }

    public func contains(_ point: Point) -> Bool {
        point.x >= origin.x && point.x < origin.x + width && point.y >= origin.y && point.y < origin.y + 1
    }
}
