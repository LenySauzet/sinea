import SwiftUI

struct Arrival: ViewModifier {
    let isShown: Bool
    let distance: CGFloat
    let animation: Animation?

    func body(content: Content) -> some View {
        content.animation(animation) { content in
            content
                .opacity(isShown ? 1 : 0)
                .offset(y: isShown ? 0 : distance)
        }
    }
}
