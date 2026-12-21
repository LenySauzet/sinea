import SwiftUI

struct HubSidebar: View {
    @Binding var selection: HubSection
    let isCollapsed: Bool
    let status: AppMenu.Status?
    let shortcut: Shortcut?
    let openKeyboard: () -> Void
    let openSettings: () -> Void
    let openHelp: () -> Void
    @FocusState private var isFocused: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            SidebarBrand(isCollapsed: isCollapsed, width: rowWidth)
                .frame(height: Metrics.Hub.sidebarRowHeight)
                .padding(.top, Metrics.Hub.titlebarHeight + 6)
                .padding(.bottom, 20)
            sections
            Spacer(minLength: Space.l)
            statusArea
                .padding(.bottom, 10)
            SidebarRow(
                title: "Settings", symbol: Symbol.general, keys: ["⌘", ","], showsKeys: true, isCollapsed: isCollapsed, width: rowWidth,
                action: openSettings)
            SidebarRow(title: "Help", symbol: "questionmark.circle", isCollapsed: isCollapsed, width: rowWidth, action: openHelp)
                .padding(.bottom, 10)
        }
        .padding(.horizontal, Metrics.Hub.sidebarInset)
        .sidebarHoverPill()
        .frame(width: isCollapsed ? Metrics.Hub.railWidth : Metrics.Hub.sidebarWidth, alignment: .leading)
    }

    private var rowWidth: CGFloat {
        isCollapsed ? Metrics.Hub.railRowWidth : Metrics.Hub.sidebarRowWidth
    }

    private var sections: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(HubSection.groups, id: \.title) { group in
                VStack(alignment: .leading, spacing: 2) {
                    groupTitle(group.title, dividesInRail: group.title != HubSection.groups.first?.title)
                    ForEach(group.sections) { section in
                        row(section)
                    }
                }
                .padding(.bottom, Space.l)
            }
        }
        .sidebarSelectionPill(width: rowWidth)
        .focusable()
        .focused($isFocused)
        .focusEffectDisabled()
        .onMoveCommand { direction in
            switch direction {
            case .up: if let previous = selection.previous { select(previous) }
            case .down: if let next = selection.next { select(next) }
            default: break
            }
        }
        .animation(Motion.adaptive(Motion.selection, reduceMotion: reduceMotion), value: selection)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Sections")
    }

    private func groupTitle(_ title: String, dividesInRail: Bool) -> some View {
        Text(title)
            .textRole(.label)
            .foregroundStyle(Palette.Ink.tertiary)
            .fixedSize()
            .padding(.leading, Metrics.Hub.sidebarRowPadding + 2)
            .padding(.bottom, 4)
            .frame(width: rowWidth, alignment: .leading)
            .sidebarLabel(isCollapsed)
            .overlay {
                Capsule()
                    .fill(Palette.Line.hairline)
                    .frame(width: 18, height: 1)
                    .opacity(dividesInRail ? 1 : 0)
                    .padding(.bottom, 4)
                    .sidebarLabel(!isCollapsed)
            }
            .accessibilityAddTraits(.isHeader)
    }

    private var statusArea: some View {
        ZStack(alignment: .bottomLeading) {
            SidebarStatusCard(status: status, shortcut: shortcut, openKeyboard: openKeyboard)
                .frame(width: Metrics.Hub.sidebarRowWidth)
                .sidebarLabel(isCollapsed)
            SidebarStatusButton(status: status, shortcut: shortcut, openKeyboard: openKeyboard)
                .sidebarLabel(!isCollapsed)
        }
        .frame(width: rowWidth, alignment: .bottomLeading)
    }

    private func row(_ section: HubSection) -> some View {
        SidebarRow(
            title: section.title, symbol: section.symbol, keys: ["⌘", "\(section.number)"], isSelected: section == selection,
            isCollapsed: isCollapsed, width: rowWidth
        ) { select(section) }
        .accessibilityHint("Command \(section.number)")
    }

    private func select(_ section: HubSection) {
        selection = section
    }
}
