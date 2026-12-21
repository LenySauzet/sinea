import SwiftUI

nonisolated enum Palette {
    static let surface = Color(white: 0.055)
    static let surfaceStroke = Color.white.opacity(0.09)
    static let keyFill = Color.white.opacity(0.065)
    static let keyStroke = Color.white.opacity(0.07)
    static let functionKeyFill = Color.white.opacity(0.035)
    static let keyHover = Color.white.opacity(0.13)
    static let keyPressed = Color.white.opacity(0.24)
    static let keyEmphasis = Color.white.opacity(0.1)
    static let ink = Color.white
    static let inkInverse = Color.black

    static let primaryText = Color.white.opacity(0.92)
    static let secondaryText = Color.white.opacity(0.5)
    static let tertiaryText = Color.white.opacity(0.28)

    static let trailStart = Color(red: 0.18, green: 0.2, blue: 1)
    static let trailMiddle = Color(red: 0.55, green: 0.4, blue: 0.98)
    static let trailEnd = Color(red: 0.55, green: 0.84, blue: 1)
    static let trailStrokeStops: [SIMD3<Double>] = [
        SIMD3(0.2, 0.18, 0.92),
        SIMD3(0.52, 0.36, 1),
        SIMD3(0.58, 0.74, 1),
    ]
    static let trailMuted = Color.white.opacity(0.35)
    static let selection = Color(red: 0.22, green: 0.18, blue: 0.48).opacity(0.6)
    static let selectedText = Color(red: 0.7, green: 0.64, blue: 1)
    static let caret = Color(red: 0.7, green: 0.6, blue: 1)

    static let trailGradient = Gradient(colors: [trailStart, trailMiddle, trailEnd])
}
