import SwiftUI

struct SettingsView: View {
    @Bindable var settings: SettingsStore
    let history: HistoryStore
    let hotKey: HotKey
    let permissions: PermissionCenter
    let data: DataStore
    let showWelcome: () -> Void
    let openHub: (HubSection) -> Void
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
        .onAppear { NSApp.activate() }
    }

    @ViewBuilder
    private func pane(_ tab: SettingsTab) -> some View {
        switch tab {
        case .general: GeneralSettings(settings: settings, hotKey: hotKey, permissions: permissions, showWelcome: showWelcome)
        case .writing: WritingSettings(settings: settings, permissions: permissions)
        case .trackpad: TrackpadSettings(settings: settings) { openHub(.gestures) }
        case .permissions: PermissionsSettings(permissions: permissions)
        case .privacy: PrivacySettings(settings: settings, history: history, data: data)
        case .about: AboutSettings()
        }
    }
}
