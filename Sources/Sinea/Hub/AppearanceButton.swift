import SwiftUI

struct AppearanceButton: View {
    @Bindable var settings: SettingsStore
    @Environment(\.colorScheme) private var colorScheme

    private static let choices: [(appearance: Appearance, title: String, symbol: String)] = [
        (.light, "Light", "sun.max"), (.dark, "Dark", "moon"), (.system, "System", "circle.lefthalf.filled"),
    ]

    var body: some View {
        MenuButton(items: items) {
            Image(systemName: colorScheme == .dark ? "moon" : "sun.max")
                .font(.system(size: Metrics.Hub.titlebarActionGlyph))
                .contentTransition(.symbolEffect(.replace))
        }
        .buttonStyle(.titlebar)
        .richTooltip("Appearance", alignment: .bottom)
        .accessibilityLabel("Appearance")
        .accessibilityValue(settings.appearance.title)
    }

    private func items() -> [MenuItem] {
        Self.choices.map { choice in
            MenuItem(
                id: choice.appearance.rawValue, title: choice.title, systemImage: choice.symbol,
                isChecked: settings.appearance == choice.appearance, kind: .action { settings.appearance = choice.appearance })
        }
    }
}
