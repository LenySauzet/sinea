import SwiftUI

struct HubMenuRow: View {
    let item: MenuItem
    let isHighlighted: Bool
    let reservesSymbol: Bool
    let hover: (Bool) -> Void
    let perform: () -> Void

    var body: some View {
        Button(action: perform) {
            HStack(spacing: Space.s) {
                if let systemImage = item.systemImage {
                    Image(systemName: systemImage)
                        .font(.system(size: 13, weight: .regular))
                        .foregroundStyle(symbolColor)
                        .frame(width: Metrics.Popover.symbolWidth)
                } else if reservesSymbol {
                    Color.clear.frame(width: Metrics.Popover.symbolWidth, height: 1)
                }
                Text(item.title)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(item.isEnabled ? Palette.Ink.primary : Palette.Ink.disabled)
                    .lineLimit(1)
                Spacer(minLength: Space.m)
                if item.isChecked {
                    Image(systemName: "checkmark")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(Palette.Signal.accentText)
                        .transition(.scale(scale: 0.6).combined(with: .opacity))
                }
                if let shortcut = item.shortcut {
                    Text(shortcut.glyphs)
                        .textRole(.caption)
                        .foregroundStyle(Palette.Ink.tertiary)
                        .fixedSize()
                }
            }
            .padding(.horizontal, Space.s)
            .frame(height: Metrics.Popover.rowHeight)
            .contentShape(Rectangle())
            .sidebarHoverSource(isHighlighted)
        }
        .buttonStyle(.plain)
        .disabled(!item.isEnabled)
        .interactivePointer()
        .onHover(perform: hover)
        .accessibilityLabel(item.title)
        .accessibilityAddTraits(item.isChecked ? .isSelected : [])
    }

    private var symbolColor: Color {
        guard item.isEnabled else { return Palette.Ink.disabled }
        if let tint = item.tint { return tint }
        return isHighlighted ? Palette.Ink.primary : Palette.Ink.secondary
    }
}
