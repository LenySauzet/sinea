import SwiftUI

struct SettingsSidebar: View {
    @Binding var selection: SettingsTab
    @FocusState private var isFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(SettingsTab.groups, id: \.title) { group in
                VStack(alignment: .leading, spacing: 2) {
                    Text(group.title.uppercased())
                        .textRole(.overline)
                        .foregroundStyle(Palette.Ink.tertiary)
                        .padding(.leading, 10)
                        .padding(.bottom, 6)
                        .accessibilityLabel(group.title)
                        .accessibilityAddTraits(.isHeader)
                    ForEach(group.tabs) { tab in
                        row(tab)
                    }
                }
                .padding(.bottom, 20)
            }
            Spacer(minLength: 0)
            row(.about)
            Text("Sinea \(Bundle.main.shortVersion)")
                .textRole(.caption)
                .foregroundStyle(Palette.Ink.tertiary)
                .padding(.leading, 10)
                .padding(.top, 10)
                .accessibilityLabel("Version \(Bundle.main.shortVersion)")
        }
        .padding(.horizontal, 10)
        .padding(.top, 24)
        .padding(.bottom, 16)
        .sidebarSelectionPill()
        .sidebarHoverPill()
        .focusable()
        .focused($isFocused)
        .focusEffectDisabled()
        .onMoveCommand { direction in
            switch direction {
            case .up: if let previous = selection.previous { selection = previous }
            case .down: if let next = selection.next { selection = next }
            default: break
            }
        }
        .onAppear { isFocused = true }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Settings sections")
    }

    private func row(_ tab: SettingsTab) -> some View {
        SidebarRow(title: tab.title, symbol: tab.symbol, isSelected: tab == selection) { selection = tab }
    }
}
