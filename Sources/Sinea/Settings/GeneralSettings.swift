import SwiftUI

struct GeneralSettings: View {
    @Bindable var settings: SettingsStore
    let hotKey: HotKey
    let permissions: PermissionCenter
    let showWelcome: () -> Void

    var body: some View {
        SettingsPane {
            SettingsGroup("Appearance") {
                AppearancePicker(selection: $settings.appearance)
                    .padding(Space.l)
            }
            SettingsGroup("Open the keyboard") {
                ShortcutRecorder(settings: settings, hotKey: hotKey)
                let trackpad = permissions.status(of: .trackpadContacts)
                SettingsToggle("Swipe down with three fingers", detail: trackpad.reason, isOn: $settings.opensWithSwipe)
                    .disabled(!trackpad.isGranted)
                SettingsToggle(
                    "Show the pill", detail: "A small bar at the bottom of the screen. Click it or swipe up on it.",
                    isOn: $settings.showsPill)
            }
            SettingsGroup("Startup") {
                SettingsToggle(
                    "Open Sinea at login", detail: loginProblem,
                    isOn: Binding(get: { permissions.launchesAtLogin }, set: permissions.setLaunchesAtLogin)
                ) {
                    if permissions.loginItemError != nil {
                        Button("Open…") { permissions.openSystemSettings(for: .loginItem) }
                            .buttonStyle(.pill(.ghost, size: .small))
                    }
                }
                SettingsToggle(
                    "Show in the menu bar", detail: "If you hide it, open Sinea from Spotlight.", isOn: $settings.showsMenuBarItem)
            }
            SettingsGroup {
                SettingsRow("Welcome tour", detail: "The gestures, one at a time, in about three minutes.") {
                    Button("Show Again", action: showWelcome).buttonStyle(.pill(.ghost, size: .small))
                }
            }
        }
    }

    private var loginProblem: String? {
        guard permissions.loginItemError != nil else { return nil }
        return "macOS didn’t allow this. Check System Settings › \(permissions.paneLocation(for: .loginItem) ?? "")."
    }
}
