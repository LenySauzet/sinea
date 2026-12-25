import SwiftUI

struct HubMenu: View {
    let items: [MenuItem]
    let dismiss: () -> Void
    @State private var highlighted: String?
    @FocusState private var isFocused: Bool
    @AccessibilityFocusState private var voiceOverFocus: String?

    init(items: [MenuItem], highlighted: String? = nil, dismiss: @escaping () -> Void) {
        self.items = items
        self.dismiss = dismiss
        _highlighted = State(initialValue: highlighted)
    }

    private var navigation: HubMenuNavigation {
        let selectable = items.filter { item in
            guard item.isEnabled, case .action = item.kind else { return false }
            return true
        }
        return HubMenuNavigation(selectable: selectable.map(\.id), highlighted: highlighted)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(items) { item in
                row(item)
            }
        }
        .padding(Metrics.Popover.inset)
        .frame(width: Metrics.Popover.menuWidth)
        .sidebarHoverPill(fill: Palette.Navigation.panelHover)
        .focusable()
        .focused($isFocused)
        .focusEffectDisabled()
        .onKeyPress(keys: [.upArrow, .downArrow, .return, .space]) { press in
            switch press.key {
            case .upArrow: navigate { $0.move(.up) }
            case .downArrow: navigate { $0.move(.down) }
            default:
                guard let id = navigation.highlighted, let item = items.first(where: { $0.id == id }) else { return .ignored }
                choose(item)
            }
            return .handled
        }
        .onAppear {
            isFocused = true
            voiceOverFocus = navigation.highlighted ?? navigation.selectable.first
        }
    }

    @ViewBuilder
    private func row(_ item: MenuItem) -> some View {
        switch item.kind {
        case .action:
            HubMenuRow(
                item: item, isHighlighted: navigation.highlighted == item.id,
                reservesSymbol: items.contains { $0.systemImage != nil }
            ) { isHovered in
                navigate { $0.hover(item.id, isHovered: isHovered) }
            } perform: {
                choose(item)
            }
            .accessibilityFocused($voiceOverFocus, equals: item.id)
        case .divider:
            Rectangle()
                .fill(Palette.Line.hairline)
                .frame(height: 0.5)
                .padding(.horizontal, Space.s)
                .padding(.vertical, Space.xs)
                .accessibilityHidden(true)
        case .note, .submenu:
            header(item.title, subtitle: item.subtitle)
        }
    }

    private func header(_ title: String, subtitle: String?) -> some View {
        HStack(spacing: 10) {
            Monogram(name: title, size: Metrics.Popover.monogram)
            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .displayRole(.notice)
                    .foregroundStyle(Palette.Ink.primary)
                    .lineLimit(1)
                if let subtitle {
                    Text(subtitle)
                        .textRole(.caption)
                        .foregroundStyle(Palette.Ink.tertiary)
                }
            }
        }
        .padding(.horizontal, Space.xs + 2)
        .padding(.top, Space.xs + 2)
        .padding(.bottom, Space.xs)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }

    private func navigate(_ change: (inout HubMenuNavigation) -> Void) {
        var next = navigation
        change(&next)
        highlighted = next.highlighted
    }

    private func choose(_ item: MenuItem) {
        guard item.isEnabled, case .action(let perform) = item.kind else { return }
        dismiss()
        perform()
    }
}
