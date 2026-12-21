nonisolated struct Interaction: Equatable, Sendable {
    var isHovered = false
    var isPressed = false
    var isFocused = false

    static let rest = Interaction()
    static let hovered = Interaction(isHovered: true)
    static let pressed = Interaction(isHovered: true, isPressed: true)
    static let focused = Interaction(isFocused: true)
}
