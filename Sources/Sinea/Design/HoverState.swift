import SwiftUI

struct HoverState: ViewModifier {
    @Binding var isHovered: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.isScrolling) private var isScrolling

    func body(content: Content) -> some View {
        content.onHover { hovering in
            guard !(hovering && isScrolling) else { return }
            withAnimation(Motion.adaptive(hovering ? Motion.hoverIn : Motion.hoverOut, reduceMotion: reduceMotion)) {
                isHovered = hovering
            }
        }
    }
}
