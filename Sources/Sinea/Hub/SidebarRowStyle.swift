import SwiftUI

struct SidebarRowStyle: ButtonStyle {
    let isSelected: Bool

    func makeBody(configuration: Configuration) -> some View {
        SidebarRowBody(label: configuration.label, isPressed: configuration.isPressed, isSelected: isSelected)
    }
}

private struct SidebarRowBody<Label: View>: View {
    let label: Label
    let isPressed: Bool
    let isSelected: Bool
    @State private var isHovered = false
    @Environment(\.pinnedInteraction) private var pinned
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let state = pinned ?? Interaction(isHovered: isHovered, isPressed: isPressed)
        let shape = RoundedRectangle(cornerRadius: Radius.row, style: .continuous)
        label
            .foregroundStyle(isSelected || state.isHovered ? Palette.Ink.primary : Palette.Ink.secondary)
            .padding(.horizontal, 10)
            .frame(height: Metrics.Hub.sidebarRowHeight)
            .background(shape.fill(fill(state)))
            .contentShape(shape)
            .scaleEffect(state.isPressed && !reduceMotion ? 0.985 : 1)
            .animation(state.isPressed ? Motion.pressDown : Motion.pressUp, value: state.isPressed)
            .hoverState($isHovered)
    }

    private func fill(_ state: Interaction) -> Color {
        if isSelected { return state.isPressed ? Palette.Navigation.selectionPressed : .clear }
        if state.isPressed { return Palette.Navigation.pressed }
        return state.isHovered ? Palette.Navigation.hover : .clear
    }
}
