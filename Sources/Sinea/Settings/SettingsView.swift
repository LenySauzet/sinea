import SwiftUI

struct SettingsView: View {
    @Bindable var settings: SettingsStore
    let history: HistoryStore
    let hotKey: HotKey
    let permissions: PermissionCenter
    let data: DataStore
    let showWelcome: () -> Void
    let openHub: (HubSection) -> Void
    let notify: (String) -> Void
    let eraseEverything: () -> Void
    @AppStorage(SettingsTab.storageKey) private var tab = SettingsTab.general

    var body: some View {
        TabView(selection: $tab) {
            ForEach(SettingsTab.allCases) { tab in
                Tab(tab.title, systemImage: tab.symbol, value: tab) {
                    pane(tab)
                        .formStyle(.grouped)
                        .frame(width: Metrics.SettingsWindow.width)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .windowAppearance(settings.appearance)
        .onAppear { NSApp.activate() }
    }

    @ViewBuilder
    private func pane(_ tab: SettingsTab) -> some View {
        switch tab {
        case .general: GeneralSettings(settings: settings, hotKey: hotKey, permissions: permissions, showWelcome: showWelcome)
        case .writing: WritingSettings(settings: settings, permissions: permissions)
        case .trackpad: TrackpadSettings(settings: settings, permissions: permissions) { openHub(.gestures) }
        case .permissions: PermissionsSettings(settings: settings, permissions: permissions, notify: notify)
        case .privacy: PrivacySettings(settings: settings, history: history, data: data, notify: notify, eraseEverything: eraseEverything)
        case .about: AboutSettings { openHub(.gestures) }
        }
    }
}
