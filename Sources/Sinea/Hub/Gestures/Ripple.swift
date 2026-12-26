import CoreGraphics

nonisolated struct Ripple: Equatable, Sendable {
    var center: CGPoint
    var progress: Double
    var strength: Double = 1
    var isClick = false

    var isVisible: Bool { progress > 0 && progress < 1 && strength > 0 }

    var ringRadius: CGFloat { isClick ? 10 + 5 * Easing.settle(progress) : 11 + 14 * Easing.settle(progress) }

    var ringWidth: CGFloat { isClick ? 2.4 - 1.4 * Easing.settle(progress) : 1.5 - 1.2 * Easing.settle(progress) }

    var ringOpacity: Double { (isClick ? 0.85 : 0.5) * strength * pow(1 - progress, isClick ? 1.2 : 1.6) }

    var glowRadius: CGFloat { isClick ? 10 + 3 * Easing.settle(progress) : 11 + 8 * Easing.settle(progress) }

    var glowOpacity: Double { (isClick ? 0.5 : 0.35) * strength * (1 - Easing.settle(progress)) }
}
