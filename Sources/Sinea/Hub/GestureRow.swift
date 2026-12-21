import SwiftUI

struct GestureRow: View {
    let gesture: HubGesture
    let isSelected: Bool
    var isFocused = false
    let select: () -> Void
    let hover: (Bool) -> Void
    @State private var isHovered = false
    @Environment(\.pinnedInteraction) private var pinned

    var body: some View {
        let hovered = pinned?.isHovered ?? isHovered
        let shape = RoundedRectangle(cornerRadius: 10, style: .continuous)
        Button(action: select) {
            HStack(spacing: 10) {
                Image(systemName: gesture.symbol)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(isSelected ? Palette.Signal.accentText : Palette.Ink.secondary)
                    .frame(width: 26, height: 26)
                    .background(
                        RoundedRectangle(cornerRadius: Radius.iconButton, style: .continuous)
                            .fill(isSelected ? Palette.Signal.accentWash : Palette.Surface.raised))
                Text(gesture.title)
                    .font(.system(size: 13, weight: isSelected ? .semibold : .regular))
                    .foregroundStyle(gesture.isTurnedOff ? Palette.Ink.tertiary : Palette.Ink.primary)
                    .lineLimit(1)
                Spacer(minLength: Space.xs)
                if gesture.isTurnedOff {
                    Text("Off").font(.system(size: 11, weight: .medium)).foregroundStyle(Palette.Ink.tertiary)
                }
                if isSelected {
                    Image(systemName: "play.fill").font(.system(size: 9)).foregroundStyle(Palette.Signal.accentText)
                }
            }
            .padding(.horizontal, 8)
            .frame(height: 38)
            .background(shape.fill(isSelected ? Palette.Surface.raised : hovered ? Palette.Surface.card : .clear))
            .overlay(shape.strokeBorder(isSelected ? Palette.Line.separator : .clear, lineWidth: 0.5))
            .focusRing(isFocused && isSelected, in: shape)
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .interactivePointer()
        .hoverState($isHovered)
        .onHover(perform: hover)
        .accessibilityLabel(gesture.spokenDescription)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
