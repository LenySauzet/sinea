import SwiftUI

struct SidebarRow: View {
    let title: String
    let symbol: String
    var keys: [String] = []
    var showsKeys = false
    var isSelected = false
    var isCollapsed = false
    var width: CGFloat?
    let action: () -> Void
    @State private var bounces = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: symbol)
                    .font(.system(size: Metrics.Hub.sidebarSymbol, weight: .regular))
                    .foregroundStyle(isSelected ? AnyShapeStyle(Palette.Signal.accentText) : AnyShapeStyle(.primary))
                    .symbolEffect(.bounce.down, options: .nonRepeating, value: bounces)
                    .frame(width: Metrics.Hub.sidebarSymbolWidth)
                HStack(spacing: 10) {
                    Text(title)
                        .font(.system(size: 13, weight: isSelected ? .semibold : .medium))
                        .lineLimit(1)
                        .fixedSize()
                    Spacer(minLength: 0)
                    if showsKeys {
                        Text(keys.joined())
                            .textRole(.caption)
                            .foregroundStyle(Palette.Ink.tertiary)
                            .fixedSize()
                    }
                }
                .sidebarLabel(isCollapsed)
            }
        }
        .buttonStyle(SidebarRowStyle(isSelected: isSelected, width: width))
        .richTooltip(title, keys: keys, alignment: .trailing, isEnabled: isCollapsed)
        .sidebarSelectionSource(isSelected)
        .accessibilityLabel(title)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .onChange(of: isSelected) {
            if isSelected && !reduceMotion { bounces += 1 }
        }
    }
}
