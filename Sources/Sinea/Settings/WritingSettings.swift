import SineaAssist
import SineaCore
import SwiftUI

struct WritingSettings: View {
    @Bindable var settings: SettingsStore
    let permissions: PermissionCenter

    var body: some View {
        SettingsPane {
            SettingsGroup("Language") {
                SettingsRow("Language") {
                    ChipPicker(label: "Language", selection: $settings.language, options: Language.allCases, title: \.nativeTitle)
                }
                SettingsRow {
                    VStack(alignment: .leading, spacing: 6) {
                        SettingsLabel(title: "Keyboard layout", detail: layoutMismatch)
                        if layoutMismatch != nil {
                            Button("Switch to \(settings.language.defaultLayout.title) Too") {
                                settings.layout = settings.language.defaultLayout
                            }
                            .buttonStyle(.pill(.ghost, size: .small))
                        }
                    }
                } trailing: {
                    ChipPicker(label: "Keyboard layout", selection: $settings.layout, options: LayoutID.allCases, title: \.title)
                }
                SettingsToggle(
                    "Detect the other language", detail: "Spelling and punctuation follow each sentence. The layout stays.",
                    isOn: $settings.detectsLanguage)
            }
            SettingsGroup("Tracing") {
                let wholeSentence = permissions.availability(of: .wholeSentence)
                SettingsToggle(
                    "Whole sentences in one stroke", detail: wholeSentence.reason ?? "Glide from word to word without lifting.",
                    isOn: wholeSentence.isAvailable ? $settings.tracesPhrases : .constant(false)
                ) {
                    if wholeSentence.isAvailable {
                        Text("French · AZERTY")
                            .font(.system(size: 10.5, weight: .semibold))
                            .foregroundStyle(Palette.Signal.accentText)
                            .padding(.horizontal, 7)
                            .frame(height: 18)
                            .background(Capsule(style: .continuous).fill(Palette.Signal.accentWash))
                            .accessibilityHidden(true)
                    }
                }
                .disabled(!wholeSentence.isAvailable)
            }
            SettingsGroup("Cleanup") {
                if permissions.assistant == .turnedOff {
                    SettingsRow("Clean up before inserting", detail: "Requires Apple Intelligence.") {
                        Button("Turn On…") { permissions.open(.appleIntelligence) }
                            .buttonStyle(.pill(.ghost, size: .small))
                    }
                } else {
                    let cleanUp = permissions.availability(of: .cleanUp)
                    SettingsToggle(
                        "Clean up before inserting", detail: cleanUpDetail,
                        isOn: cleanUp.isAvailable ? $settings.revisesText : .constant(false)
                    )
                    .disabled(!cleanUp.isAvailable)
                }
                SettingsRow("Send without cleanup") {
                    KeyCombination(["⌥", "return"])
                }
            }
            SettingsGroup("Learning") {
                SettingsToggle(
                    "Learn words I use often",
                    detail: settings.learnsFromWriting
                        ? "They appear under Dictionary › Learned, where you can forget them."
                        : "Off while “Keep traces and sent texts” is off in Privacy & Data.",
                    isOn: settings.learnsFromWriting ? $settings.learnsWords : .constant(false)
                )
                .disabled(!settings.learnsFromWriting)
            }
        }
    }

    private var layoutMismatch: String? {
        guard settings.layout != settings.language.defaultLayout else { return nil }
        return "\(settings.language.title) is usually written with \(settings.language.defaultLayout.title)."
    }

    private var cleanUpDetail: String {
        switch permissions.assistant {
        case .deviceNotEligible: "Requires Apple Intelligence, which this Mac doesn’t support."
        case .modelNotReady: "Apple Intelligence is still getting ready. Try again in a few minutes."
        case .available, .turnedOff, .unknown:
            "Punctuation, capitals, accents, hesitations and repetitions, on this Mac. Your words stay yours."
        }
    }
}
