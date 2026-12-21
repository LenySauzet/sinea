import SwiftUI

struct ChipPicker<Value: Hashable>: View {
    let label: String
    @Binding var selection: Value
    let options: [Value]
    let title: (Value) -> String

    var body: some View {
        HStack(spacing: 6) {
            ForEach(options, id: \.self) { option in
                let isSelected = option == selection
                Button(title(option)) { selection = option }
                    .buttonStyle(ChipButtonStyle(isSelected: isSelected))
                    .accessibilityAddTraits(isSelected ? [.isSelected] : [])
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(label)
    }
}

private struct ChipButtonStyle: ButtonStyle {
    let isSelected: Bool

    func makeBody(configuration: Configuration) -> some View {
        Chip(label: configuration.label, isSelected: isSelected, isPressed: configuration.isPressed)
            .interactivePointer()
    }
}

private struct Chip<Label: View>: View {
    let label: Label
    let isSelected: Bool
    let isPressed: Bool
    @State private var isHovered = false
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.isFocused) private var isFocused
    @Environment(\.pinnedInteraction) private var pinned
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let state = pinned ?? Interaction(isHovered: isHovered, isPressed: isPressed, isFocused: isFocused)
        let shape = RoundedRectangle(cornerRadius: Radius.chip, style: .continuous)
        label
            .font(.system(size: 12, weight: isSelected ? .semibold : .regular))
            .foregroundStyle(foreground(state))
            .padding(.horizontal, 12)
            .frame(height: 28)
            .background(shape.fill(fill(state)))
            .overlay(
                shape.strokeBorder(
                    isSelected ? Palette.Signal.accent : Palette.Line.separator, lineWidth: isSelected ? 1.2 : 0.5)
            )
            .contentShape(shape)
            .focusRing(state.isFocused, in: shape)
            .scaleEffect(state.isPressed && !reduceMotion ? 0.97 : 1)
            .animation(state.isPressed ? Motion.pressDown : Motion.pressUp, value: state.isPressed)
            .animation(Motion.chip, value: isSelected)
            .hoverState($isHovered)
            .focusEffectDisabled()
    }

    private func foreground(_ state: Interaction) -> Color {
        guard isEnabled else { return Palette.Ink.disabled }
        return isSelected || state.isHovered ? Palette.Ink.primary : Palette.Ink.secondary
    }

    private func fill(_ state: Interaction) -> Color {
        if isSelected { return Palette.Signal.accentWash }
        if state.isPressed { return Palette.Surface.pressed }
        return state.isHovered ? Palette.Surface.raised : Palette.Surface.card
    }
}
