import SwiftUI

struct HubTitlebarActions: View {
    @Bindable var settings: SettingsStore
    let isPaused: Bool
    let togglePause: () -> Void
    let openKeyboard: () -> Void
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        HStack(spacing: Metrics.Hub.titlebarActionGap) {
            Button(action: togglePause) {
                Image(systemName: isPaused ? "play.circle" : "pause.circle")
                    .font(.system(size: Metrics.Hub.titlebarActionGlyph))
                    .contentTransition(.symbolEffect(.replace))
            }
            .buttonStyle(.titlebar)
            .richTooltip(isPaused ? "Paused · Resume Sinea" : "Pause Sinea", alignment: .bottom)
            .accessibilityLabel(isPaused ? "Resume Sinea" : "Pause Sinea")
            Button(action: toggleAppearance) {
                Image(systemName: isDark ? "moon" : "sun.max")
                    .font(.system(size: Metrics.Hub.titlebarActionGlyph))
                    .contentTransition(.symbolEffect(.replace))
            }
            .buttonStyle(.titlebar)
            .richTooltip(isDark ? "Dark Appearance · Switch to Light" : "Light Appearance · Switch to Dark", alignment: .bottom)
            .accessibilityLabel(isDark ? "Switch to Light Appearance" : "Switch to Dark Appearance")
            Button(action: openKeyboard) {
                Image(systemName: "keyboard")
                    .font(.system(size: Metrics.Hub.titlebarActionGlyph))
            }
            .buttonStyle(.titlebar)
            .richTooltip("Open Keyboard", keys: settings.shortcut?.keys ?? [], alignment: .bottomTrailing)
            .accessibilityLabel("Open Keyboard")
        }
    }

    private var isDark: Bool {
        colorScheme == .dark
    }

    private func toggleAppearance() {
        settings.appearance = isDark ? .light : .dark
    }
}
