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
        Form {
            Section {
                HStack(spacing: Space.m) {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 15))
                        .foregroundStyle(Palette.Ink.secondary)
                        .frame(width: 30, height: 30)
                        .background(Circle().fill(Palette.Surface.raised))
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Everything stays on this Mac").fontWeight(.medium)
                        Text("Sinea never connects to the internet. Cleanup runs on Apple Intelligence, on this Mac.")
                            .font(.system(size: 11))
                            .foregroundStyle(Palette.Ink.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .accessibilityElement(children: .combine)
            }
            storedSection
            eraseSection
        }
        .task { await measure() }
        .destructiveConfirmation($confirmation)
        .alert("Couldn’t export to this folder. Choose another location.", isPresented: $exportFailed) {
            Button("OK", role: .cancel) {}
        }
    }

    private var storedSection: some View {
        Section {
            Toggle(isOn: $settings.learnsFromWriting) {
                Text("Keep traces and sent texts")
                Text("Used for your progress and to learn how you trace. When off, Sinea keeps only daily totals.")
            }
            sizeRow(.traces, value: (bytes[.traces] ?? 0).dataSize())
            sizeRow(.sentTexts, value: (bytes[.sentTexts] ?? 0).dataSize())
            sizeRow(.learning, value: Self.count(data.learnedWords, "word", "words"))
            sizeRow(.practice, value: Self.count(practiceSentences, "sentence", "sentences"))
            sizeRow(.history, value: "\(history.entries.count) of \(HistoryStore.limit)")
        } header: {
            Text("Stored on this Mac")
        } footer: {
            HStack {
                Spacer()
                Button("Show in Finder", action: showInFinder)
                Button("Export…", action: export)
            }
            .controlSize(.small)
        }
    }

    private var eraseSection: some View {
        Section("Erase") {
            eraseRow(.statistics, button: "Erase…") {
                DestructiveConfirmation(
                    title: "Erase statistics and activity?",
                    message:
                        "Your accuracy, speed, activity grid and milestones start over. Traces and words are kept. This can’t be undone.",
                    verb: "Erase"
                ) { erase([.statistics], done: "Statistics erased") }
            }
            LabeledContent("Traces, sentences and sent texts") {
                Button("Erase…") {
                    confirmation = DestructiveConfirmation(
                        title: "Erase traces, sentences and sent texts?",
                        message: Self.eraseTracesMessage(traces: bytes[.traces] ?? 0, sentTexts: bytes[.sentTexts] ?? 0),
                        verb: "Erase"
                    ) { erase([.traces, .sentTexts], done: "Traces erased") }
                }
                .disabled(stored.isDisjoint(with: [.traces, .sentTexts]))
            }
            eraseRow(.learning, button: "Forget…") {
                DestructiveConfirmation(
                    title: "Forget \(Self.count(data.learnedWords, "learned word", "learned words"))?",
                    message: "Words you added yourself are kept. Sinea will learn again as you write.",
                    verb: "Forget"
                ) { erase([.learning], done: "Learned words forgotten") }
            }
            eraseRow(.history, button: "Clear…") {
                DestructiveConfirmation(
                    title: "Clear recent texts?", message: "The texts under Insert Again will be removed.", verb: "Clear"
                ) { erase([.history], done: "Recent texts cleared") }
            }
            LabeledContent("Everything, including settings") {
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
            }
        }
    }

    private func sizeRow(_ category: DataCategory, value: String) -> some View {
        LabeledContent(category.title) {
            Text(value).foregroundStyle(Palette.Ink.secondary).monospacedDigit()
        }
    }

    private func eraseRow(_ category: DataCategory, button: String, confirm: @escaping () -> DestructiveConfirmation) -> some View {
        LabeledContent(category.title) {
            Button(button) { confirmation = confirm() }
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

    static func count(_ value: Int, _ singular: String, _ plural: String) -> String {
        "\(value.formatted(.number.locale(Locale(identifier: "en_US")))) \(value == 1 ? singular : plural)"
    }

    static func eraseTracesMessage(traces: Int, sentTexts: Int) -> String {
        let parts = [(traces, "traces"), (sentTexts, "sent texts")].filter { $0.0 > 0 }.map { "\($0.0.dataSize()) of \($0.1)" }
        let what = parts.isEmpty ? "Your traces and sent texts" : parts.joined(separator: " and ")
        return "\(what) will be deleted from this Mac. Your progress keeps its daily totals. This can’t be undone."
    }
}
