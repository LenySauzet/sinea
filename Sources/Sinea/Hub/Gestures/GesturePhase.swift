nonisolated struct GesturePhase: Equatable, Sendable {
    static let steps = 24

    var isFiring = false
    var step = 0

    init() {}

    init(_ frame: GestureFrame) {
        isFiring = frame.isFiring
        step = frame.isResting ? 0 : min(Int(frame.progress * Double(Self.steps)) + 1, Self.steps)
    }
}
