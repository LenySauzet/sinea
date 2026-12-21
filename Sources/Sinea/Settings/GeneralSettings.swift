import SwiftUI

struct GeneralSettings: View {
    @Bindable var settings: SettingsStore
    let hotKey: HotKey
    let permissions: PermissionCenter
    let showWelcome: () -> Void

    var body: some View {
        Form {
            Section {
                Toggle(isOn: Binding(get: { permissions.launchesAtLogin }, set: permissions.setLaunchesAtLogin)) {
                    Text("Open Sinea at login")
                    if let problem = permissions.loginItemError {
                        Text(problem).foregroundStyle(Palette.Signal.warning)
                    }
                }
                Toggle(isOn: $settings.showsMenuBarItem) {
                    Text("Show in the menu bar")
                    Text("If you hide it, open Sinea from Spotlight.")
                }
            }
            Section("Open the keyboard") {
                Picker(selection: $settings.shortcut) {
                    ForEach(Shortcut.allCases) { Text($0.title).tag($0) }
                } label: {
                    Text("Shortcut")
                    if hotKey.registrationFailed {
                        Text("\(settings.shortcut.title) is already used by another app or by macOS. Choose another shortcut.")
                            .foregroundStyle(Palette.Signal.warning)
                    }
                }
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
