import SineaAssist
import SineaCore
import SwiftUI

struct WritingSettings: View {
    @Bindable var settings: SettingsStore
    let permissions: PermissionCenter

    var body: some View {
        Form {
            Section("Language") {
                Picker("Language", selection: $settings.language) {
                    ForEach(Language.allCases, id: \.self) { Text($0.nativeTitle).tag($0) }
                }
                Picker(selection: $settings.layout) {
                    ForEach(LayoutID.allCases, id: \.self) { Text($0.title).tag($0) }
                } label: {
                    Text("Keyboard layout")
                    if settings.layout != settings.language.defaultLayout {
                        HStack(alignment: .firstTextBaseline) {
                            Text("\(settings.language.title) is usually written with \(settings.language.defaultLayout.title).")
                            Button("Switch to \(settings.language.defaultLayout.title) Too") {
                                settings.layout = settings.language.defaultLayout
                            }
                            .controlSize(.small)
                        }
                    }
                }
                Toggle(isOn: $settings.detectsLanguage) {
                    Text("Detect the other language")
                    Text("When a sentence is in the other language, Sinea switches spelling and punctuation. The layout stays the same.")
                }
            }
            Section("Tracing") {
                let wholeSentence = permissions.availability(of: .wholeSentence)
                Toggle(isOn: wholeSentence.isAvailable ? $settings.tracesPhrases : .constant(false)) {
                    Text("Trace whole sentences in one stroke")
                    Text(wholeSentence.reason ?? "Glide from word to word without lifting.")
                }
                .disabled(!wholeSentence.isAvailable)
            }
            Section("Cleanup") {
                if permissions.assistant == .turnedOff {
                    LabeledContent {
                        Button("Turn On…") { permissions.open(.appleIntelligence) }
                    } label: {
                        Text("Clean up before inserting")
                        Text("Requires Apple Intelligence.")
                    }
                } else {
                    let cleanUp = permissions.availability(of: .cleanUp)
                    Toggle(isOn: cleanUp.isAvailable ? $settings.revisesText : .constant(false)) {
                        Text("Clean up before inserting")
                        Text(cleanUpDetail)
                    }
                    .disabled(!cleanUp.isAvailable)
                }
            }
            Section("Learning") {
                Toggle(isOn: settings.learnsFromWriting ? $settings.learnsWords : .constant(false)) {
                    Text("Learn words I use often")
                    Text(
                        settings.learnsFromWriting
                            ? "They appear under Dictionary › Learned, where you can forget them."
                            : "Off while “Keep traces and sent texts” is off in Privacy & Data.")
                }
                .disabled(!settings.learnsFromWriting)
            }
        }
    }

    private var cleanUpDetail: String {
        switch permissions.assistant {
        case .deviceNotEligible: "Requires Apple Intelligence, which this Mac doesn’t support."
        case .modelNotReady: "Apple Intelligence is still getting ready. Try again in a few minutes."
        case .available, .turnedOff, .unknown:
            "Fixes punctuation, capitals, accents, hesitations and repetitions on this Mac. Your words stay yours. ⌥ Return sends without cleanup."
        }
    }
}
