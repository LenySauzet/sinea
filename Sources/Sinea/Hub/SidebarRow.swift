import SwiftUI

struct SidebarRow: View {
    let title: String
    let symbol: String
    var shortcut: String?
    var isSelected = false
    let action: () -> Void
    @State private var isHovered = false
    @State private var bounces = 0
    @Environment(\.pinnedInteraction) private var pinned
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let hovered = pinned?.isHovered ?? isHovered
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: symbol)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(isSelected ? Palette.Signal.accentText : Palette.Ink.secondary)
                    .symbolEffect(.bounce.down, options: .nonRepeating, value: bounces)
                    .frame(width: 18)
                Text(title)
                    .font(.system(size: 13, weight: isSelected ? .semibold : .medium))
                    .foregroundStyle(isSelected || hovered ? Palette.Ink.primary : Palette.Ink.secondary)
                    .lineLimit(1)
                Spacer(minLength: 0)
                if let shortcut {
                    Text(shortcut)
                        .textRole(.caption)
                        .foregroundStyle(Palette.Ink.tertiary)
                }
            }
            .padding(.horizontal, 10)
            .frame(height: Metrics.Hub.sidebarRowHeight)
            .background {
                if hovered && !isSelected {
                    RoundedRectangle(cornerRadius: Radius.row, style: .continuous)
                        .fill(colorScheme == .dark ? Color.white.opacity(0.035) : Color.black.opacity(0.035))
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .hoverState($isHovered)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .onChange(of: isSelected) {
            if isSelected && !reduceMotion { bounces += 1 }
        }
    }
}
