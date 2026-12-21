import SineaCore
import SwiftUI

struct SettingsView: View {
    @Bindable var settings: SettingsStore
    let stats: StatsStore
    let history: HistoryStore
    let hotKey: HotKey
    let permissions: PermissionCenter
    let data: DataStore
    @State private var newWord = ""
    @State private var newTrigger = ""
    @State private var newExpansion = ""

    var body: some View {
        Form {
            Section {
                Picker("Language", selection: $settings.language) {
                    ForEach(Language.allCases, id: \.self) { Text($0.title).tag($0) }
                }
                Toggle("Switch language when I write in the other one", isOn: $settings.detectsLanguage)
                Picker("Layout", selection: $settings.layout) {
                    ForEach(LayoutID.allCases, id: \.self) { Text($0.title).tag($0) }
                }
                Picker("Shortcut", selection: $settings.shortcut) {
                    ForEach(Shortcut.allCases) { Text($0.title).tag($0) }
                }
            } footer: {
                if hotKey.registrationFailed {
                    Label(
                        "Another app already uses \(settings.shortcut.title). Choose another shortcut.",
                        systemImage: "exclamationmark.triangle"
                    )
                    .foregroundStyle(.secondary)
                }
            }

            Section {
                Toggle("Trace whole sentences in one stroke", isOn: $settings.tracesPhrases)
            } footer: {
                Text(
                    permissions.availability(of: .wholeSentence).reason
                        ?? "Glide from word to word without lifting: Sinea finds where each word ends. French with the AZERTY layout."
                )
                .foregroundStyle(.secondary)
            }

            Section {
                Toggle("Pill at the bottom of the screen", isOn: $settings.showsPill)
                Toggle("Swipe down with three fingers to open", isOn: $settings.opensWithSwipe)
                Toggle("Haptic feedback", isOn: $settings.playsHaptics)
            }

            Section {
                Toggle("Clean up before inserting", isOn: $settings.revisesText)
                    .disabled(!permissions.availability(of: .cleanUp).isAvailable)
            } footer: {
                Text(
                    permissions.availability(of: .cleanUp).reason
                        ?? "Fixes misread words, punctuation, agreement, hesitations and repetitions, on your Mac. ⌥⏎ inserts the text as traced."
                )
                .foregroundStyle(.secondary)
            }

            Section {
                ForEach(settings.customWords, id: \.self) { word in
                    HStack {
                        Text(word)
                        Spacer()
                        Button("Remove", systemImage: "minus.circle") { settings.removeCustomWord(word) }
                            .labelStyle(.iconOnly)
                            .buttonStyle(.borderless)
                    }
                }
                TextField("Add a word", text: $newWord)
                    .onSubmit(addWord)
            } header: {
                Text("Personal words")
            } footer: {
                Text("Names, technical terms, jargon: they can be swiped like any other word.")
                    .foregroundStyle(.secondary)
            }

            Section {
                ForEach(settings.textShortcuts) { shortcut in
                    HStack {
                        Text(shortcut.trigger).monospaced()
                        Text(shortcut.expansion)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                        Spacer()
                        Button("Remove", systemImage: "minus.circle") { settings.removeTextShortcut(shortcut) }
                            .labelStyle(.iconOnly)
                            .buttonStyle(.borderless)
                    }
                }
                HStack {
                    TextField("Abbreviation", text: $newTrigger)
                        .frame(width: 110)
                    TextField("Text", text: $newExpansion)
                        .onSubmit(addShortcut)
                }
                .labelsHidden()
            } header: {
                Text("Text shortcuts")
            } footer: {
                Text("Type or swipe the abbreviation: it is replaced by its text.")
                    .foregroundStyle(.secondary)
            }

            Section {
                LabeledContent("Speed", value: stats.stats.wordsPerMinute.map { "\($0) words / min" } ?? "—")
                LabeledContent(
                    "Words right on the first try",
                    value: stats.stats.firstTryRate.map { $0.formatted(.percent.precision(.fractionLength(0))) } ?? "—")
                Toggle("Keep my traces and typing measurements", isOn: $settings.learnsFromWriting)
                HStack {
                    Button("Reset Statistics") { data.erase([.statistics]) }
                    Button("Erase Traces and Measurements") { data.erase([.recordings, .learning]) }
                    Button("Clear History") { data.erase([.history]) }
                        .disabled(history.entries.isEmpty)
                }
                .buttonStyle(.link)
            } header: {
                Text("Statistics and data")
            } footer: {
                Text("Everything stays on this Mac. Statistics appear after a few minutes of writing.")
                    .foregroundStyle(.secondary)
            }

            Section {
                Toggle("Open at login", isOn: Binding(get: { permissions.launchesAtLogin }, set: permissions.setLaunchesAtLogin))
                LabeledContent(Capability.pasting.title) {
                    if permissions.status(of: .pasting).isGranted {
                        Text("Allowed").foregroundStyle(.secondary)
                    } else {
                        Button("Allow…") { permissions.resolve(.pasting) }
                    }
                }
            } footer: {
                if let problem = permissions.loginItemError {
                    Label(problem, systemImage: "exclamationmark.triangle")
                        .foregroundStyle(.secondary)
                }
            }
        }
        .formStyle(.grouped)
        .frame(width: 460)
        .fixedSize(horizontal: false, vertical: true)
        .onAppear { NSApp.activate() }
    }

    private func addShortcut() {
        settings.addTextShortcut(trigger: newTrigger, expansion: newExpansion)
        newTrigger = ""
        newExpansion = ""
    }

    private func addWord() {
        settings.addCustomWord(newWord)
        newWord = ""
    }
}
