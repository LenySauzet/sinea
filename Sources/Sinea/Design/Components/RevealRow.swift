import SwiftUI

struct RevealRow<Leading: View, Actions: View, Values: View>: View {
    var isSelected = false
    var isFocused = false
    var alignment = VerticalAlignment.center
    @ViewBuilder let leading: Leading
    @ViewBuilder let actions: Actions
    @ViewBuilder let values: Values
    @State private var isHovered = false
    @Environment(\.pinnedInteraction) private var pinned
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let revealed = pinned?.isHovered ?? (isHovered || isFocused)
        HStack(alignment: alignment, spacing: 0) {
            leading.frame(maxWidth: .infinity, alignment: .leading)
            HStack(spacing: 6) { actions }
                .padding(.trailing, 14)
                .opacity(revealed ? 1 : 0)
                .offset(x: revealed || reduceMotion ? 0 : 6)
                .allowsHitTesting(revealed)
                .animation(Motion.adaptive(Motion.rowReveal, reduceMotion: reduceMotion), value: revealed)
            values
        }
        .padding(.horizontal, 14)
        .frame(minHeight: 40)
        .interactivePointer()
        .background {
            let shape = RoundedRectangle(cornerRadius: Radius.row, style: .continuous)
            shape.fill(isSelected ? Palette.Signal.accentWash : revealed ? Palette.Surface.raised : .clear)
                .overlay(shape.strokeBorder(isSelected ? Palette.Signal.accent.opacity(0.6) : .clear, lineWidth: 1))
                .focusRing(isFocused, in: shape)
        }
        .contentShape(Rectangle())
        .hoverState($isHovered)
        .accessibilityElement(children: .contain)
    }
}
