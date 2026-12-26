import CoreGraphics

nonisolated struct Pointer: Equatable, Sendable {
    var position: CGPoint
    var opacity: Double = 1
    var press: Double = 0
}
