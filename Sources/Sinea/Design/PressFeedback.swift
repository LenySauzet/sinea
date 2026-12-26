import SwiftUI

struct PressFeedback: ViewModifier {
    let isPressed: Bool
    let scale: CGFloat
    let isHovered: Bool
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .scaleEffect(reduceMotion ? 1 : isPressed ? scale : isHovered && isEnabled ? Motion.hoverScale : 1)
            .opacity(isPressed && reduceMotion ? Motion.pressOpacity : 1)
            .animation(Motion.hoverGrow, value: isHovered)
            .animation(isPressed ? Motion.pressDown : Motion.pressUp, value: isPressed)
    }
}
