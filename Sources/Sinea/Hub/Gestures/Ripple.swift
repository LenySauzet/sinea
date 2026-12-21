import CoreGraphics

nonisolated struct Ripple: Equatable, Sendable {
    var center: CGPoint
    var progress: Double
    var strength: Double = 1

    var isVisible: Bool { progress > 0 && progress < 1 && strength > 0 }

    var ringRadius: CGFloat { 11 + 14 * Easing.settle(progress) }

    var ringWidth: CGFloat { 1.5 - 1.2 * Easing.settle(progress) }

    var ringOpacity: Double { 0.5 * strength * pow(1 - progress, 1.6) }

    var glowRadius: CGFloat { 11 + 8 * Easing.settle(progress) }

    var glowOpacity: Double { 0.35 * strength * (1 - Easing.settle(progress)) }
}
