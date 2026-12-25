import SwiftUI

struct AppearanceButton: View {
    @Bindable var settings: SettingsStore
    @Binding var isPresented: Bool
    @Environment(\.colorScheme) private var colorScheme

    private static let choices: [(appearance: Appearance, title: String, symbol: String)] = [
        (.light, "Light", "sun.max"), (.dark, "Dark", "moon"), (.system, "System", "circle.lefthalf.filled"),
    ]

    var body: some View {
        Button {
            isPresented.toggle()
        } label: {
            Image(systemName: colorScheme == .dark ? "moon" : "sun.max")
                .font(.system(size: Metrics.Hub.titlebarActionGlyph))
                .contentTransition(.symbolEffect(.replace))
        }
        .buttonStyle(.titlebar)
        .richTooltip("Appearance", alignment: .bottom, isEnabled: !isPresented)
        .accessibilityLabel("Appearance")
        .accessibilityValue(settings.appearance.title)
        .hubPopover(isPresented: $isPresented, label: "Appearance") {
            HubMenu(items: items) { isPresented = false }
        }
    }

    var items: [MenuItem] {
        Self.choices.map { choice in
            MenuItem(
                id: choice.appearance.rawValue, title: choice.title, systemImage: choice.symbol,
                isChecked: settings.appearance == choice.appearance, kind: .action { settings.appearance = choice.appearance })
        }
    }
}
