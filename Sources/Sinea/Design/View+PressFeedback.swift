import SwiftUI

extension View {
    func pressFeedback(_ isPressed: Bool, scale: CGFloat = Motion.pressScale) -> some View {
        modifier(PressFeedback(isPressed: isPressed, scale: scale))
    }
}
