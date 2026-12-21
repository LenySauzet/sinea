import SwiftUI

struct TitlebarButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        TitlebarButton(label: configuration.label, isPressed: configuration.isPressed)
            .interactivePointer()
    }
}

extension ButtonStyle where Self == TitlebarButtonStyle {
    static var titlebar: TitlebarButtonStyle { TitlebarButtonStyle() }
}

private struct TitlebarButton<Label: View>: View {
    let label: Label
    let isPressed: Bool
    @State private var isHovered = false
    @Environment(\.isFocused) private var isFocused
    @Environment(\.pinnedInteraction) private var pinned
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let state = pinned ?? Interaction(isHovered: isHovered, isPressed: isPressed, isFocused: isFocused)
        let shape = RoundedRectangle(cornerRadius: Radius.control, style: .continuous)
        label
            .font(.system(size: Metrics.Hub.titlebarGlyph, weight: .regular))
            .foregroundStyle(Palette.Ink.primary)
            .frame(width: Metrics.Hub.titlebarButton.width, height: Metrics.Hub.titlebarButton.height)
            .background(shape.fill(fill(state)))
            .contentShape(shape)
            .focusRing(state.isFocused, in: shape)
            .scaleEffect(state.isPressed && !reduceMotion ? 0.94 : 1)
            .animation(state.isPressed ? Motion.pressDown : Motion.pressUp, value: state.isPressed)
            .hoverState($isHovered)
            .focusEffectDisabled()
    }

    private func fill(_ state: Interaction) -> Color {
        if state.isPressed { return Palette.Surface.pressed }
        return state.isHovered ? Palette.Surface.raised : .clear
    }
}
