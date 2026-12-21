import SwiftUI

struct TrackpadSettings: View {
    @Bindable var settings: SettingsStore
    let seeGestures: () -> Void

    var body: some View {
        Form {
            Section("Gestures") {
                Toggle("Swipe down with three fingers to open", isOn: $settings.opensWithSwipe)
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
    }
}
