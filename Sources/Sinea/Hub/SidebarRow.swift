import SwiftUI

struct SidebarRow: View {
    let title: String
    let symbol: String
    var shortcut: String?
    var isSelected = false
    let action: () -> Void
    @State private var bounces = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: symbol)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(isSelected ? AnyShapeStyle(Palette.Signal.accentText) : AnyShapeStyle(.primary))
                    .symbolEffect(.bounce.down, options: .nonRepeating, value: bounces)
                    .frame(width: 18)
                Text(title)
                    .font(.system(size: 13, weight: isSelected ? .semibold : .medium))
                    .lineLimit(1)
                Spacer(minLength: 0)
                if let shortcut {
                    Text(shortcut)
                        .textRole(.caption)
                        .foregroundStyle(Palette.Ink.tertiary)
                }
            }
        }
        .buttonStyle(SidebarRowStyle(isSelected: isSelected))
        .sidebarSelectionSource(isSelected)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .onChange(of: isSelected) {
            if isSelected && !reduceMotion { bounces += 1 }
        }
    }
}
