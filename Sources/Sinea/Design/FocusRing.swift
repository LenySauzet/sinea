import SwiftUI

struct FocusRing<RingShape: InsettableShape>: ViewModifier {
    static var width: CGFloat { 3 }
    static var gap: CGFloat { 2 }

    let isVisible: Bool
    let shape: RingShape

    func body(content: Content) -> some View {
        content.overlay {
            shape.inset(by: -(Self.gap + Self.width))
                .strokeBorder(Palette.Signal.focus, lineWidth: Self.width)
                .opacity(isVisible ? 1 : 0)
                .animation(Motion.focus, value: isVisible)
                .allowsHitTesting(false)
        }
    }
}
