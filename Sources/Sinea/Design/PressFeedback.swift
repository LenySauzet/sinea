import SwiftUI

struct PressFeedback: ViewModifier {
    let isPressed: Bool
    let scale: CGFloat
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .scaleEffect(isPressed && !reduceMotion ? scale : 1)
            .opacity(isPressed && reduceMotion ? Motion.pressOpacity : 1)
            .animation(isPressed ? Motion.pressDown : Motion.pressUp, value: isPressed)
    }
}
