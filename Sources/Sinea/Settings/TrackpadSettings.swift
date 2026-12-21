import SwiftUI

struct TrackpadSettings: View {
    @Bindable var settings: SettingsStore
    let permissions: PermissionCenter
    let seeGestures: () -> Void
    var readConflict: () -> TrackpadConflict? = TrackpadConflict.system
    @State private var conflict: TrackpadConflict?

    var body: some View {
        SettingsPane {
            SettingsGroup("System gestures") {
                if let conflict {
                    SettingsRow {
                        VStack(alignment: .leading, spacing: Space.s) {
                            StatusLabel(conflict.explanation, status: .warning)
                                .font(.system(size: 13))
                                .fixedSize(horizontal: false, vertical: true)
                            HStack(spacing: Space.s) {
                                Button(conflict.settingsTitle) { permissions.open(conflict.pane) }
                                    .buttonStyle(.pill(.primary, size: .small))
                                Button("Check Again") { self.conflict = readConflict() }
                                    .buttonStyle(.pill(.ghost, size: .small))
                            }
                            .padding(.leading, 24)
                        }
                    } trailing: {
                        EmptyView()
                    }
                } else {
                    SettingsRow {
                        StatusLabel("No conflict with macOS gestures", status: .success).font(.system(size: 13))
                    } trailing: {
                        Button("Check Again") { conflict = readConflict() }
                            .buttonStyle(.pill(.ghost, size: .small))
                    }
                }
            }
            SettingsGroup("Gestures") {
                let trackpad = permissions.status(of: .trackpadContacts)
                SettingsToggle("Swipe down with three fingers to open", detail: trackpad.reason, isOn: $settings.opensWithSwipe)
                    .disabled(!trackpad.isGranted)
                SettingsToggle(
                    "Haptic feedback", detail: "A light tap on the trackpad when a word is written, sent or deleted.",
                    isOn: $settings.playsHaptics)
                SettingsRow("All gestures", detail: "Each swipe and tap, played on a trackpad.") {
                    Button("See All Gestures", action: seeGestures).buttonStyle(.pill(.ghost, size: .small))
                }
            }
        }
        .onAppear { conflict = readConflict() }
    }
}
