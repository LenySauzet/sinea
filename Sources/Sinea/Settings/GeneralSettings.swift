import SwiftUI

struct GeneralSettings: View {
    @Bindable var settings: SettingsStore
    let hotKey: HotKey
    let permissions: PermissionCenter
    let showWelcome: () -> Void

    var body: some View {
        Form {
            Section("Appearance") {
                AppearancePicker(selection: $settings.appearance)
                    .padding(.vertical, Space.xs)
            }
            Section {
                Toggle(isOn: Binding(get: { permissions.launchesAtLogin }, set: permissions.setLaunchesAtLogin)) {
                    Text("Open Sinea at login")
                    if permissions.loginItemError != nil {
                        HStack(alignment: .firstTextBaseline) {
                            Text("macOS didn’t allow this. Check System Settings › \(permissions.paneLocation(for: .loginItem) ?? "").")
                                .foregroundStyle(Palette.Signal.warning)
                            Button("Open…") { permissions.openSystemSettings(for: .loginItem) }
                                .controlSize(.small)
                        }
                    }
                }
                Toggle(isOn: $settings.showsMenuBarItem) {
                    Text("Show in the menu bar")
                    Text("If you hide it, open Sinea from Spotlight.")
                }
            }
            Section("Open the keyboard") {
                ShortcutRecorder(settings: settings, hotKey: hotKey)
                Toggle(isOn: $settings.showsPill) {
                    Text("Show the pill")
                    Text("A small bar at the bottom of the screen. Click it or swipe up on it.")
                }
            }
            Section {
                LabeledContent("Welcome tour") {
                    Button("Show Again", action: showWelcome)
                }
            }
        }
    }
}
