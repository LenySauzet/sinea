import SwiftUI

struct PrivacySettings: View {
    @Bindable var settings: SettingsStore
    let history: HistoryStore
    let data: DataStore
    @State private var confirmation: DestructiveConfirmation?

    var body: some View {
        Form {
            Section {
                Label {
                    Text("Everything stays on this Mac").fontWeight(.medium)
                    Text("Sinea never connects to the internet. Cleanup runs on Apple Intelligence, on this Mac.")
                } icon: {
                    Image(systemName: "lock.fill")
                }
            }
            Section("Stored on this Mac") {
                Toggle(isOn: $settings.learnsFromWriting) {
                    Text("Keep traces and sent texts")
                    Text("Used for your progress and to learn how you trace.")
                }
            }
            Section("Erase") {
                eraseRow("Statistics and activity", button: "Erase…") {
                    DestructiveConfirmation(
                        title: "Erase statistics and activity?",
                        message: "Your accuracy, speed and activity start over. Traces and words are kept. This can’t be undone.",
                        verb: "Erase"
                    ) { data.erase([.statistics]) }
                }
                eraseRow("Traces, learned words and sent texts", button: "Erase…") {
                    DestructiveConfirmation(
                        title: "Erase traces, learned words and sent texts?",
                        message: "They will be deleted from this Mac. Your progress keeps its daily totals. This can’t be undone.",
                        verb: "Erase"
                    ) { data.erase([.recordings, .learning]) }
                }
                eraseRow("Recent texts", button: "Clear…") {
                    DestructiveConfirmation(
                        title: "Clear recent texts?", message: "The texts under Insert Again will be removed.", verb: "Clear"
                    ) { data.erase([.history]) }
                }
                .disabled(history.entries.isEmpty)
            }
        }
        .destructiveConfirmation($confirmation)
    }

    private func eraseRow(_ title: String, button: String, confirm: @escaping () -> DestructiveConfirmation) -> some View {
        LabeledContent(title) {
            Button(button) { confirmation = confirm() }
        }
    }
}
