import SwiftUI

struct IconButtonStyle: ButtonStyle {
    enum Kind {
        case inline
        case compact
        case onArt
    }

    let kind: Kind
    var tint: Color?
    var wash: Color?

    func makeBody(configuration: Configuration) -> some View {
        IconButton(label: configuration.label, isPressed: configuration.isPressed, kind: kind, tint: tint, wash: wash)
            .interactivePointer()
    }
}

extension ButtonStyle where Self == IconButtonStyle {
    static func icon(_ kind: IconButtonStyle.Kind = .inline, tint: Color? = nil, wash: Color? = nil) -> IconButtonStyle {
        IconButtonStyle(kind: kind, tint: tint, wash: wash)
    }
}

private struct IconButton<Label: View>: View {
    let label: Label
    let isPressed: Bool
    let kind: IconButtonStyle.Kind
    let tint: Color?
    let wash: Color?
    @State private var isHovered = false
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.isFocused) private var isFocused
    @Environment(\.pinnedInteraction) private var pinned
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let state = pinned ?? Interaction(isHovered: isHovered, isPressed: isPressed, isFocused: isFocused)
        content(state)
            .contentShape(Rectangle())
            .scaleEffect(state.isPressed && !reduceMotion ? 0.94 : 1)
            .animation(state.isPressed ? Motion.pressDown : Motion.pressUp, value: state.isPressed)
            .hoverState($isHovered)
            .focusEffectDisabled()
    }

    @ViewBuilder
    private func content(_ state: Interaction) -> some View {
        switch kind {
        case .inline:
            let shape = RoundedRectangle(cornerRadius: Radius.iconButton, style: .continuous)
            label
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(isEnabled ? tint ?? Palette.Ink.secondary : Palette.Ink.disabled)
                .frame(width: 26, height: 24)
                .background(shape.fill(wash ?? (state.isHovered || state.isPressed ? Palette.Surface.pressed : Palette.Surface.raised)))
                .focusRing(state.isFocused, in: shape)
        case .compact:
            let shape = RoundedRectangle(cornerRadius: Radius.keyChip, style: .continuous)
            let isActive = state.isHovered || state.isPressed
            label
                .font(.system(size: 9, weight: .bold))
                .foregroundStyle(isEnabled ? tint ?? (isActive ? Palette.Ink.primary : Palette.Ink.tertiary) : Palette.Ink.disabled)
                .frame(width: 20, height: 20)
                .background(shape.fill(wash ?? (isActive ? Palette.Navigation.panelHover : .clear)))
                .focusRing(state.isFocused, in: shape)
        case .onArt:
            label
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(.white.opacity(0.85))
                .frame(width: 24, height: 24)
                .background(Circle().fill(.white.opacity(state.isHovered || state.isPressed ? 0.24 : 0.14)))
                .focusRing(state.isFocused, in: Circle())
        }
    }
}
