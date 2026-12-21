import SwiftUI

struct SidebarRowStyle: ButtonStyle {
    let isSelected: Bool
    var width: CGFloat?

    func makeBody(configuration: Configuration) -> some View {
        SidebarRowBody(label: configuration.label, isPressed: configuration.isPressed, isSelected: isSelected, width: width)
            .interactivePointer()
    }
}

private struct SidebarRowBody<Label: View>: View {
    let label: Label
    let isPressed: Bool
    let isSelected: Bool
    let width: CGFloat?
    @State private var isHovered = false
    @Environment(\.pinnedInteraction) private var pinned
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let state = pinned ?? Interaction(isHovered: isHovered, isPressed: isPressed)
        let shape = RoundedRectangle(cornerRadius: Radius.row, style: .continuous)
        label
            .foregroundStyle(isSelected || state.isHovered ? Palette.Ink.primary : Palette.Ink.secondary)
            .padding(.horizontal, Metrics.Hub.sidebarRowPadding)
            .frame(width: width, alignment: .leading)
            .frame(height: Metrics.Hub.sidebarRowHeight)
            .clipShape(shape)
            .background(shape.fill(fill(state)))
            .contentShape(shape)
            .sidebarHoverSource(state.isHovered)
            .scaleEffect(state.isPressed && !reduceMotion ? 0.985 : 1)
            .animation(state.isPressed ? Motion.pressDown : Motion.pressUp, value: state.isPressed)
            .hoverState($isHovered)
    }

    private func fill(_ state: Interaction) -> Color {
        if isSelected { return state.isPressed ? Palette.Navigation.selectionPressed : .clear }
        return state.isPressed ? Palette.Navigation.pressed : .clear
    }
}
