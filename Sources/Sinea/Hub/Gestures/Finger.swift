import CoreGraphics

nonisolated struct Finger: Equatable, Sendable {
    static let diameter: CGFloat = 21

    var position: CGPoint
    var scale: Double = 1
    var opacity: Double = 1
    var halo: Double = 0
    var glow: Double = 0
}
