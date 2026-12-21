import SwiftUI

struct HubSidebar: View {
    @Binding var selection: HubSection
    let status: AppMenu.Status?
    let shortcut: Shortcut?
    let openKeyboard: () -> Void
    let openSettings: () -> Void
    let openHelp: () -> Void
    @Namespace private var namespace
    @FocusState private var isFocused: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            brand
                .padding(.top, Metrics.Hub.titlebarHeight - 2)
                .padding(.leading, 12)
                .padding(.bottom, 22)
            sections
            Spacer(minLength: Space.l)
            SidebarStatusCard(status: status, shortcut: shortcut, openKeyboard: openKeyboard)
                .padding(.bottom, 10)
            SidebarRow(title: "Settings", symbol: Symbol.general, shortcut: "⌘,", action: openSettings)
            SidebarRow(title: "Help", symbol: "questionmark.circle", action: openHelp)
                .padding(.bottom, 10)
        }
        .padding(.horizontal, 10)
        .frame(width: Metrics.Hub.sidebarWidth)
    }

    private var brand: some View {
        HStack(spacing: 9) {
            Image(nsImage: NSApp.applicationIconImage)
                .resizable()
                .interpolation(.high)
                .frame(width: 24, height: 24)
                .accessibilityHidden(true)
            Text("Sinea")
                .displayRole(.wordmark)
                .foregroundStyle(Palette.Ink.primary)
                .accessibilityAddTraits(.isHeader)
        }
    }

    private var sections: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(HubSection.groups, id: \.title) { group in
                VStack(alignment: .leading, spacing: 2) {
                    Text(group.title)
                        .textRole(.label)
                        .foregroundStyle(Palette.Ink.tertiary)
                        .padding(.leading, 10)
                        .padding(.bottom, 4)
                        .accessibilityAddTraits(.isHeader)
                    ForEach(group.sections) { section in
                        row(section)
                    }
                }
                .padding(.bottom, Space.l)
            }
        }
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

    private func row(_ section: HubSection) -> some View {
        let isSelected = section == selection
        return SidebarRow(title: section.title, symbol: section.symbol, isSelected: isSelected) { select(section) }
            .background {
                if isSelected {
                    SidebarSelection()
                        .matchedGeometryEffect(id: "selection", in: namespace)
                }
            }
            .accessibilityHint("Command \(section.number)")
    }

    private func select(_ section: HubSection) {
        selection = section
    }
}
