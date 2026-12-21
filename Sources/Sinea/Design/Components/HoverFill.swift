import SwiftUI

struct HoverFill<FillShape: InsettableShape>: ViewModifier {
    enum Kind {
        case row
        case card
    }

    let kind: Kind
    let shape: FillShape
    var isSelected = false
    @State private var isHovered = false
    @Environment(\.pinnedInteraction) private var pinned

    func body(content: Content) -> some View {
        let hovered = pinned?.isHovered ?? isHovered
        content
            .background(shape.fill(fill(hovered: hovered)))
            .overlay(shape.strokeBorder(border(hovered: hovered), lineWidth: isSelected ? 1 : 0.5))
            .contentShape(shape)
            .hoverState($isHovered)
    }

    private func fill(hovered: Bool) -> Color {
        if isSelected { return Palette.Signal.accentWash }
        switch kind {
        case .row: return hovered ? Palette.Surface.raised : .clear
        case .card: return hovered ? Palette.Surface.raised : Palette.Surface.card
        }
    }

    private func border(hovered: Bool) -> Color {
        if isSelected { return Palette.Signal.accent.opacity(0.6) }
        switch kind {
        case .row: return .clear
        case .card: return hovered ? Palette.Line.separator : Palette.Line.hairline
        }
    }
}
