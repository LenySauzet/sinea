import SwiftUI

struct SettingsView: View {
    @Bindable var model: HubModel
    @Bindable var settings: SettingsStore
    let history: HistoryStore
    let hotKey: HotKey
    let permissions: PermissionCenter
    let data: DataStore
    let license: LicenseCenter
    let updates: UpdateCenter
    let showWelcome: () -> Void
    let exportRecordings: () -> Void
    let eraseEverything: () -> Void
    @State private var toasts = ToastHost()

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Metrics.SettingsPanel.radius, style: .continuous)
        HStack(spacing: 0) {
            SettingsSidebar(selection: $model.settingsTab, showsLicense: license.isConfigured)
                .frame(width: Metrics.SettingsPanel.sidebarWidth)
                .frame(maxHeight: .infinity)
                .background(Palette.Surface.base)
            Rectangle()
                .fill(Palette.Line.hairline)
                .frame(width: 0.5)
            page
        }
        .background(Palette.Surface.panel)
        .clipShape(shape)
        .overlay(shape.strokeBorder(Palette.Line.separator, lineWidth: 0.5))
        .elevation(.sheet)
        .background {
            Color.clear
                .hubShortcut(.escape, modifiers: []) { model.showsSettings = false }
                .hubShortcut("[") {
                    if let previous = model.settingsTab.previous(showingLicense: license.isConfigured) { model.settingsTab = previous }
                }
                .hubShortcut("]") {
                    if let next = model.settingsTab.next(showingLicense: license.isConfigured) { model.settingsTab = next }
                }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Settings")
        .accessibilityAddTraits(.isModal)
        .onAppear { if model.settingsTab == .license, !license.isConfigured { model.settingsTab = .general } }
    }

    private var page: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .center, spacing: Space.l) {
                Text(model.settingsTab.title)
                    .textRole(.page)
                    .foregroundStyle(Palette.Ink.primary)
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: 0)
                Button {
                    model.showsSettings = false
                } label: {
                    Image(systemName: "xmark")
                }
                .buttonStyle(.icon())
                .help("Close Settings (Esc)")
                .accessibilityLabel("Close Settings")
            }
            .padding(.horizontal, Metrics.SettingsPanel.contentInset)
            .padding(.top, 26)
            .padding(.bottom, 18)
            ScrollView {
                pane(model.settingsTab)
                    .padding(.horizontal, Metrics.SettingsPanel.contentInset)
                    .padding(.top, 2)
                    .padding(.bottom, Metrics.SettingsPanel.contentInset)
                    .rigidScrollEdges()
            }
            .scrollEdgeFade()
            .id(model.settingsTab)
            .transition(.opacity)
        }
        .animation(Motion.pageOut, value: model.settingsTab)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .toastHost(toasts)
    }

    @ViewBuilder
    private func pane(_ tab: SettingsTab) -> some View {
        switch tab {
        case .general: GeneralSettings(settings: settings, hotKey: hotKey, permissions: permissions, showWelcome: showWelcome)
        case .writing: WritingSettings(settings: settings, permissions: permissions)
        case .trackpad: TrackpadSettings(settings: settings, permissions: permissions) { model.show(.gestures) }
        case .permissions: PermissionsSettings(settings: settings, permissions: permissions, notify: notify)
        case .privacy:
            PrivacySettings(
                settings: settings, history: history, data: data, checksUpdates: updates.isConfigured, checksLicense: license.isConfigured,
                notify: notify, exportRecordings: exportRecordings, eraseEverything: eraseEverything)
        case .license: LicenseSettings(license: license)
        case .about:
            AboutSettings(
                openHelp: { model.show(.gestures) }, showWhatsNew: { model.showsWhatsNew = true },
                checkForUpdates: updates.isConfigured ? { updates.checkForUpdates() } : nil)
        }
    }

    private func notify(_ message: String) {
        toasts.show(Toast(message))
    }
}
