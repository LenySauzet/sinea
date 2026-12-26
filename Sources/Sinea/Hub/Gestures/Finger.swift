import CoreGraphics

nonisolated struct Finger: Equatable, Sendable {
    static let diameter: CGFloat = 21

    var position: CGPoint
    var scale: Double = 1
    var opacity: Double = 1
    var glow: Double = 0
    var press: Double = 0
    var hold: Double = 0
    var charge: Double = 0
}
