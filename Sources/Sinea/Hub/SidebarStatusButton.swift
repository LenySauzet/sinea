import SwiftUI

struct SidebarStatusButton: View {
    let status: AppMenu.Status?
    let shortcut: Shortcut?
    let openKeyboard: () -> Void

    var body: some View {
        Button(action: status?.fix ?? openKeyboard) {
            Image(systemName: "keyboard")
                .font(.system(size: Metrics.Hub.sidebarSymbol, weight: .regular))
                .frame(width: Metrics.Hub.sidebarSymbolWidth)
                .overlay(alignment: .topTrailing) { badge.offset(x: 4, y: -3) }
        }
        .buttonStyle(SidebarRowStyle(isSelected: false, width: Metrics.Hub.railRowWidth))
        .richTooltip(tooltip, keys: status == nil ? shortcut?.keys ?? [] : [], alignment: .trailing)
        .accessibilityLabel(status == nil ? "Open Keyboard" : status?.fixTitle ?? "")
        .accessibilityValue(status?.message ?? "Ready")
    }

    private var tooltip: String {
        guard let status else { return "Ready · Open Keyboard" }
        return "\(status.message) · \(status.fixTitle)"
    }

    @ViewBuilder
    private var badge: some View {
        if status == nil {
            Circle()
                .fill(Palette.Signal.success)
                .frame(width: 6, height: 6)
                .overlay(Circle().strokeBorder(Palette.Surface.base, lineWidth: 1.5).padding(-1.5))
        } else {
            Image(systemName: Symbol.attention)
                .font(.system(size: 8.5, weight: .bold))
                .foregroundStyle(Palette.Signal.warning)
                .background(Circle().fill(Palette.Surface.base).padding(-2))
        }
    }
}
