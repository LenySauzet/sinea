import SwiftUI

struct PrivacySettings: View {
    @Bindable var settings: SettingsStore
    let history: HistoryStore
    let data: DataStore
    let notify: (String) -> Void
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
                        SettingsLabel(
                            title: "Everything stays on this Mac",
                            detail: "Sinea never connects to the internet. Cleanup runs on Apple Intelligence, on this Mac.")
                    }
                } trailing: {
                    EmptyView()
                }
            }
            SettingsGroup("Stored on this Mac") {
                SettingsToggle(
                    "Keep traces and sent texts",
                    detail: "Used for your progress and to learn how you trace. When off, Sinea keeps only daily totals.",
                    isOn: $settings.learnsFromWriting)
                sizeRow(.traces, value: (bytes[.traces] ?? 0).dataSize())
                sizeRow(.sentTexts, value: (bytes[.sentTexts] ?? 0).dataSize())
                sizeRow(.learning, value: DisplayFormat.words(data.learnedWords))
                sizeRow(.practice, value: DisplayFormat.counted(practiceSentences, "sentence", "sentences"))
                sizeRow(.history, value: "\(history.entries.count) of \(HistoryStore.limit)")
            } footer: {
                HStack(spacing: Space.s) {
                    Spacer()
                    Button("Show in Finder", action: showInFinder)
                    Button("Export…", action: export)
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
        .alert("Couldn’t export to this folder. Choose another location.", isPresented: $exportFailed) {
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
        let panel = NSSavePanel()
        panel.nameFieldStringValue = "Sinea Data"
        panel.canCreateDirectories = true
        panel.message = "Sinea saves a folder with all its files."
        panel.prompt = "Export"
        guard panel.runModal() == .OK, let folder = panel.url else { return }
        Task {
            do {
                try await data.export(to: folder)
                NSWorkspace.shared.activateFileViewerSelecting([folder])
            } catch {
                exportFailed = true
            }
        }
    }

    static func eraseTracesMessage(traces: Int, sentTexts: Int) -> String {
        let parts = [(traces, "traces"), (sentTexts, "sent texts")].filter { $0.0 > 0 }.map { "\($0.0.dataSize()) of \($0.1)" }
        let what = parts.isEmpty ? "Your traces and sent texts" : parts.joined(separator: " and ")
        return "\(what) will be deleted from this Mac. Your progress keeps its daily totals. This can’t be undone."
    }
}
