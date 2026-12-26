import SwiftUI

extension View {
    func pressFeedback(_ isPressed: Bool, scale: CGFloat = Motion.pressScale, isHovered: Bool = false) -> some View {
        modifier(PressFeedback(isPressed: isPressed, isHovered: isHovered, scale: scale))
    }
}
