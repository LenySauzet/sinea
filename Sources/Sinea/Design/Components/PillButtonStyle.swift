import SwiftUI

struct PillButtonStyle: ButtonStyle {
    enum Kind {
        case primary
        case onArt
        case ghost
        case quiet
    }

    enum Size {
        case regular
        case small

        var height: CGFloat {
            switch self {
            case .regular: 30
            case .small: 28
            }
        }
    }

    let kind: Kind
    var size = Size.regular
    var minWidth: CGFloat = 0

    func makeBody(configuration: Configuration) -> some View {
        PillButton(label: configuration.label, isPressed: configuration.isPressed, kind: kind, size: size, minWidth: minWidth)
            .interactivePointer()
    }
}

extension ButtonStyle where Self == PillButtonStyle {
    static func pill(_ kind: PillButtonStyle.Kind, size: PillButtonStyle.Size = .regular, minWidth: CGFloat = 0) -> PillButtonStyle {
        PillButtonStyle(kind: kind, size: size, minWidth: minWidth)
    }
}

private struct PillButton<Label: View>: View {
    let label: Label
    let isPressed: Bool
    let kind: PillButtonStyle.Kind
    let size: PillButtonStyle.Size
    let minWidth: CGFloat
    @State private var isHovered = false
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.isFocused) private var isFocused
    @Environment(\.pinnedInteraction) private var pinned
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let state = pinned ?? Interaction(isHovered: isHovered, isPressed: isPressed, isFocused: isFocused)
        let shape = Capsule(style: .continuous)
        label
            .font(.system(size: 13, weight: .medium))
            .imageScale(.small)
            .lineLimit(1)
            .foregroundStyle(foreground(state))
            .padding(.horizontal, 14)
            .frame(minWidth: minWidth, minHeight: size.height)
            .background(shape.fill(fill(state)))
            .overlay(shape.strokeBorder(stroke, lineWidth: 0.5))
            .overlay {
                if kind == .primary, isEnabled {
                    shape.strokeBorder(
                        LinearGradient(colors: [.white.opacity(0.28), .clear], startPoint: .top, endPoint: .bottom), lineWidth: 1)
                }
            }
            .contentShape(shape)
            .focusRing(state.isFocused && isEnabled, in: shape)
            .scaleEffect(state.isPressed && !reduceMotion && isEnabled ? 0.97 : 1)
            .animation(state.isPressed ? Motion.pressDown : Motion.pressUp, value: state.isPressed)
            .hoverState($isHovered)
            .focusEffectDisabled()
    }

    private var stroke: Color {
        kind == .ghost ? Palette.Line.separator : .clear
    }

    private func foreground(_ state: Interaction) -> Color {
        guard isEnabled else { return kind == .onArt ? Palette.Ink.onArt.opacity(0.4) : Palette.Ink.disabled }
        switch kind {
        case .primary: return Palette.Ink.onAccent
        case .onArt: return Palette.Ink.onArt
        case .ghost: return Palette.Ink.primary
        case .quiet: return state.isHovered ? Palette.Ink.primary : Palette.Ink.secondary
        }
    }

    private func fill(_ state: Interaction) -> Color {
        guard isEnabled else {
            switch kind {
            case .onArt: return Color.white.opacity(0.5)
            case .quiet: return .clear
            case .primary, .ghost: return Palette.Surface.raised
            }
        }
        switch kind {
        case .primary:
            return state.isPressed ? Palette.Signal.accentPressed : state.isHovered ? Palette.Signal.accentHover : Palette.Signal.accent
        case .onArt:
            return state.isPressed ? Color(hex: 0xDEDCE8) : state.isHovered ? Color(hex: 0xE9E8F0) : Color(hex: 0xF6F5FA)
        case .ghost:
            return state.isHovered || state.isPressed ? Palette.Surface.pressed : Palette.Surface.raised
        case .quiet:
            return state.isPressed ? Palette.Surface.pressed : state.isHovered ? Palette.Surface.raised : .clear
        }
    }
}
