import SwiftUI

struct PrivacySettings: View {
    @Bindable var settings: SettingsStore
    let history: HistoryStore
    let data: DataStore
    var checksUpdates = false
    var checksLicense = false
    let notify: (String) -> Void
    let exportRecordings: () -> Void
    let eraseEverything: () -> Void
    @State private var bytes: [DataCategory: Int] = [:]
    @State private var practiceSentences = 0
    @State private var stored: Set<DataCategory> = []
    @State private var confirmation: DestructiveConfirmation?
    @State private var exportFailed = false

    var body: some View {
        SettingsPane {
            SettingsGroup {
                SettingsRow {
                    HStack(spacing: Space.m) {
                        Image(systemName: "lock.fill")
                            .font(.system(size: 14))
                            .foregroundStyle(Palette.Signal.accentText)
                            .frame(width: 30, height: 30)
                            .background(Circle().fill(Palette.Signal.accentWash))
                            .accessibilityHidden(true)
                        let note = Self.connectionNote(updates: checksUpdates, license: checksLicense)
                        SettingsLabel(title: note.title, detail: note.detail)
                    }
                } trailing: {
                    EmptyView()
                }
            }
            SettingsGroup("Stored on this Mac") {
                SettingsToggle(
                    "Keep traces and sent texts",
                    detail: "Used for your history on Home and to learn how you trace. When off, Sinea keeps only daily totals.",
                    isOn: $settings.learnsFromWriting)
                sizeRow(.traces, value: (bytes[.traces] ?? 0).dataSize())
                sizeRow(.sentTexts, value: (bytes[.sentTexts] ?? 0).dataSize())
                sizeRow(.learning, value: DisplayFormat.words(data.learnedWords))
                sizeRow(.history, value: "\(history.entries.count) of \(HistoryStore.limit)")
            } footer: {
                HStack(spacing: Space.s) {
                    Spacer()
                    Button("Show in Finder", action: showInFinder)
                    Button("Export…", action: export)
                }
                .buttonStyle(.pill(.ghost, size: .small))
            }
            SettingsGroup("Help improve Sinea") {
                SettingsRow(
                    DataCategory.practice.title,
                    detail:
                        "Each sentence you trace in Practice is kept here with its stroke. Export them to a file you can share to help improve whole-sentence tracing. Nothing leaves this Mac unless you export it."
                ) {
                    Text(DisplayFormat.counted(practiceSentences, "sentence", "sentences"))
                        .font(.system(size: 12.5))
                        .foregroundStyle(Palette.Ink.secondary)
                        .monospacedDigit()
                        .fixedSize()
                }
            } footer: {
                HStack(spacing: Space.s) {
                    Spacer()
                    Button("Export Recordings…", action: exportRecordings)
                        .disabled(practiceSentences == 0)
                }
                .buttonStyle(.pill(.ghost, size: .small))
            }
            SettingsGroup("Erase") {
                eraseRow(.statistics, button: "Erase…") {
                    DestructiveConfirmation(
                        title: "Erase statistics and activity?",
                        message:
                            "Your accuracy, speed, activity grid and milestones start over. Traces and words are kept. This can’t be undone.",
                        verb: "Erase"
                    ) { erase([.statistics], done: "Statistics erased") }
                }
                SettingsRow("Traces, sentences and sent texts") {
                    Button("Erase…") {
                        confirmation = DestructiveConfirmation(
                            title: "Erase traces, sentences and sent texts?",
                            message: Self.eraseTracesMessage(traces: bytes[.traces] ?? 0, sentTexts: bytes[.sentTexts] ?? 0),
                            verb: "Erase"
                        ) { erase([.traces, .sentTexts], done: "Traces erased") }
                    }
                    .buttonStyle(.pill(.ghost, size: .small))
                    .disabled(stored.isDisjoint(with: [.traces, .sentTexts]))
                }
                eraseRow(.learning, button: "Forget…") {
                    DestructiveConfirmation(
                        title: "Forget \(DisplayFormat.counted(data.learnedWords, "learned word", "learned words"))?",
                        message: "Words you added yourself are kept. Sinea will learn again as you write.",
                        verb: "Forget"
                    ) { erase([.learning], done: "Learned words forgotten") }
                }
                eraseRow(.practiceProgress, button: "Reset…") {
                    DestructiveConfirmation(
                        title: "Reset practice progress?",
                        message: "Your practice accuracy, speed, streak and recent attempts start over. Practice recordings are kept.",
                        verb: "Reset"
                    ) { erase([.practiceProgress], done: "Practice progress reset") }
                }
                eraseRow(.history, button: "Clear…") {
                    DestructiveConfirmation(
                        title: "Clear recent texts?", message: "The texts under Insert Again will be removed.", verb: "Clear"
                    ) { erase([.history], done: "Recent texts cleared") }
                }
                SettingsRow("Everything, including settings") {
                    Button {
                        confirmation = DestructiveConfirmation(
                            title: "Erase everything and reset Sinea?",
                            message:
                                "All data and settings are deleted and Sinea quits. Permissions stay in System Settings until you remove them there.",
                            verb: "Erase All",
                            perform: eraseEverything)
                    } label: {
                        Text("Erase All…").foregroundStyle(Palette.Signal.critical)
                    }
                    .buttonStyle(.pill(.ghost, size: .small))
                }
            }
        }
        .task { await measure() }
        .destructiveConfirmation($confirmation)
        .alert(DataExport.failure, isPresented: $exportFailed) {
            Button("OK", role: .cancel) {}
        }
    }

    private func sizeRow(_ category: DataCategory, value: String) -> some View {
        SettingsRow(category.title) {
            Text(value).font(.system(size: 12.5)).foregroundStyle(Palette.Ink.secondary).monospacedDigit()
        }
    }

    private func eraseRow(_ category: DataCategory, button: String, confirm: @escaping () -> DestructiveConfirmation) -> some View {
        SettingsRow(category.title) {
            Button(button) { confirmation = confirm() }
                .buttonStyle(.pill(.ghost, size: .small))
                .disabled(!stored.contains(category))
        }
    }

    private func erase(_ categories: Set<DataCategory>, done: String) {
        Task {
            let erased = await data.bytes(in: categories)
            data.erase(categories)
            data.flush()
            notify(erased > 0 ? "Erased \(erased.dataSize())" : done)
            await measure()
        }
    }

    private func measure() async {
        var measured: [DataCategory: Int] = [:]
        for category in [DataCategory.traces, .sentTexts] { measured[category] = await data.bytes(in: [category]) }
        bytes = measured
        practiceSentences = await data.practiceSentences()
        stored = Set(DataCategory.allCases.filter(data.hasData(in:)))
    }

    private func showInFinder() {
        try? FileManager.default.createDirectory(at: data.directory, withIntermediateDirectories: true)
        NSWorkspace.shared.open(data.directory)
    }

    private func export() {
        Task { exportFailed = await !DataExport.run(data) }
    }

    static func connectionNote(updates: Bool, license: Bool) -> (title: String, detail: String) {
        let onDevice = "Cleanup runs on Apple Intelligence, on this Mac."
        let purposes = [
            updates ? "to check for updates" : nil,
            license ? "to verify your license with Polar (your key and this Mac’s name)" : nil,
        ].compactMap(\.self)
        guard !purposes.isEmpty else {
            return ("Everything stays on this Mac", "Sinea never connects to the internet. \(onDevice)")
        }
        return ("What you write never leaves this Mac", "Sinea goes online only \(purposes.joined(separator: " and ")). \(onDevice)")
    }

    static func eraseTracesMessage(traces: Int, sentTexts: Int) -> String {
        let parts = [(traces, "traces"), (sentTexts, "sent texts")].filter { $0.0 > 0 }.map { "\($0.0.dataSize()) of \($0.1)" }
        let what = parts.isEmpty ? "Your traces and sent texts" : parts.joined(separator: " and ")
        return "\(what) will be deleted from this Mac. Insights keep their daily totals. This can’t be undone."
    }
}
