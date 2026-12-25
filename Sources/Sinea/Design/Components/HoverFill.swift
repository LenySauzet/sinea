import SwiftUI

struct HoverFill: ViewModifier {
    @State private var isHovered = false
    @Environment(\.pinnedInteraction) private var pinned

    func body(content: Content) -> some View {
        let hovered = pinned?.isHovered ?? isHovered
        let shape = RoundedRectangle(cornerRadius: Radius.card, style: .continuous)
        content
            .background(shape.fill(hovered ? Palette.Surface.raised : Palette.Surface.card))
            .overlay(shape.strokeBorder(hovered ? Palette.Line.separator : Palette.Line.hairline, lineWidth: 0.5))
            .contentShape(shape)
            .hoverState($isHovered)
    }
}
