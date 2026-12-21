import SwiftUI

struct TrackpadSettings: View {
    @Bindable var settings: SettingsStore
    let permissions: PermissionCenter
    let seeGestures: () -> Void
    var checkConflict: () -> Bool = { AppExposeGesture.conflictsWithOpeningSwipe }
    @State private var hasConflict = false

    var body: some View {
        Form {
            Section("System gestures") {
                if hasConflict {
                    VStack(alignment: .leading, spacing: Space.s) {
                        StatusLabel("macOS uses a three-finger swipe down for App Exposé. Both will react.", status: .warning)
                            .fixedSize(horizontal: false, vertical: true)
                        HStack {
                            Button("Open Trackpad Settings") { permissions.open(.trackpad) }
                            Button("Check Again") { hasConflict = checkConflict() }
                        }
                        .controlSize(.small)
                        .padding(.leading, 24)
                    }
                } else {
                    StatusLabel("No conflict with macOS gestures", status: .success)
                }
            }
            Section("Gestures") {
                let trackpad = permissions.status(of: .trackpadContacts)
                Toggle(isOn: $settings.opensWithSwipe) {
                    Text("Swipe down with three fingers to open")
                    if let reason = trackpad.reason { Text(reason) }
                }
                .disabled(!trackpad.isGranted)
                Toggle(isOn: $settings.playsHaptics) {
                    Text("Haptic feedback")
                    Text("A light tap on the trackpad when a word is written, sent or deleted.")
                }
            }
            Section {
                LabeledContent("All gestures") {
                    Button("See All Gestures", action: seeGestures)
                }
            }
        }
        .onAppear { hasConflict = checkConflict() }
    }
}
