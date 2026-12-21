import SineaCore
import SwiftUI

struct WritingSettings: View {
    @Bindable var settings: SettingsStore
    let permissions: PermissionCenter

    var body: some View {
        Form {
            Section("Language") {
                Picker("Language", selection: $settings.language) {
                    ForEach(Language.allCases, id: \.self) { Text($0.title).tag($0) }
                }
                Picker("Keyboard layout", selection: $settings.layout) {
                    ForEach(LayoutID.allCases, id: \.self) { Text($0.title).tag($0) }
                }
                Toggle(isOn: $settings.detectsLanguage) {
                    Text("Detect the other language")
                    Text("When a sentence is in the other language, Sinea switches spelling and punctuation. The layout stays the same.")
                }
            }
            Section("Tracing") {
                Toggle(isOn: $settings.tracesPhrases) {
                    Text("Trace whole sentences in one stroke")
                    Text(permissions.availability(of: .wholeSentence).reason ?? "Glide from word to word without lifting.")
                }
                .disabled(!permissions.availability(of: .wholeSentence).isAvailable)
            }
            Section("Cleanup") {
                Toggle(isOn: $settings.revisesText) {
                    Text("Clean up before inserting")
                    Text(
                        permissions.availability(of: .cleanUp).reason
                            ?? "Fixes punctuation, capitals, accents, hesitations and repetitions on this Mac. Your words stay yours. ⌥ Return sends without cleanup."
                    )
                }
                .disabled(!permissions.availability(of: .cleanUp).isAvailable)
            }
        }
    }
}
