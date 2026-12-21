import SwiftUI

struct HoverState: ViewModifier {
    @Binding var isHovered: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content.onHover { hovering in
            withAnimation(Motion.adaptive(hovering ? Motion.hoverIn : Motion.hoverOut, reduceMotion: reduceMotion)) {
                isHovered = hovering
            }
        }
    }
}
