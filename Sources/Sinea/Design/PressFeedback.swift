import SwiftUI

struct PressFeedback: ViewModifier {
    let isPressed: Bool
    let isHovered: Bool
    let scale: CGFloat
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .scaleEffect(reduceMotion ? 1 : restingScale)
            .opacity(isPressed && reduceMotion ? Motion.pressOpacity : 1)
            .animation(isPressed ? Motion.pressDown : Motion.pressUp, value: isPressed)
            .animation(Motion.pressUp, value: isHovered)
    }

    private var restingScale: CGFloat {
        if isPressed { return scale }
        return isHovered && isEnabled ? Motion.hoverScale : 1
    }
}
