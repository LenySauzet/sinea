import CoreGraphics

nonisolated struct GestureFrame: Equatable, Sendable {
    var fingers: [Finger] = []
    var trails: [CometTrail] = []
    var ripples: [Ripple] = []
    var guides: [[CGPoint]] = []
    var keyGlow: [Character: Double] = [:]
    var ticks: [CGPoint] = []
    var padPill = 0.0
    var keycapPress: [Double] = []
    var isFiring = false
    var effect = 0.0
    var unfold = 0.0
    var reveals: [Double] = []
    var caret = 0.0
    var progress = 0.0
    var isResting = false
}
