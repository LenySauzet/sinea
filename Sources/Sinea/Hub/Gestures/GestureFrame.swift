import CoreGraphics

nonisolated struct GestureFrame: Equatable, Sendable {
    var fingers: [Finger] = []
    var trails: [CometTrail] = []
    var screenTrails: [CometTrail] = []
    var ripples: [Ripple] = []
    var screenRipples: [Ripple] = []
    var guides: [[CGPoint]] = []
    var keyGlow: [Character: Double] = [:]
    var pressedKey: Character?
    var keyPress = 0.0
    var pointer: Pointer?
    var pillHover = 0.0
    var keycapPress: [Double] = []
    var isFiring = false
    var effect = 0.0
    var unfold = 0.0
    var reveals: [Double] = []
    var caret = 0.0
    var cursorMode = 0.0
    var caption = ""
    var captionOpacity = 0.0
    var progress = 0.0
    var isResting = false
}
