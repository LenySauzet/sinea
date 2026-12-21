import SwiftUI
import UniformTypeIdentifiers

struct DictionarySection: View {
    @Bindable var settings: SettingsStore
    let personal: PersonalStore
    @State private var tab = DictionaryTab.yours
    @State private var order = WordOrder.name
    @State private var query = ""
    @State private var selection = Set<String>()
    @State private var newWord: String?
    @State private var confirmation: DestructiveConfirmation?
    @FocusState private var isAddingFocused: Bool
    @FocusState private var isSearchFocused: Bool

    private var yourWords: [DictionaryEntry] {
        DictionaryList.yourWords(settings.customWords, dates: settings.customWordDates, counts: personal.wordCounts)
    }

    private var learnedWords: [DictionaryEntry] {
        DictionaryList.learned(personal.familiarWords, counts: personal.wordCounts, excluding: settings.customWords)
    }

    var body: some View {
        let yours = yourWords
        let learned = learnedWords
        let all = tab == .yours ? yours : learned
        let shown = DictionaryList.arranged(all, matching: query, by: tab == .learned && order == .added ? .name : order)
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Picker("Words", selection: $tab) {
                    Text("Your Words  \(yours.count)").tag(DictionaryTab.yours)
                    Text("Learned  \(learned.count)").tag(DictionaryTab.learned)
                }
                .pickerStyle(.segmented)
                .labelsHidden()
                .fixedSize()
                Spacer()
                if !shown.isEmpty {
                    Text((tab == .learned && order == .added ? WordOrder.name : order).caption)
                        .textRole(.caption)
                        .foregroundStyle(Palette.Ink.tertiary)
                }
            }
            if shown.isEmpty && newWord == nil {
                emptyState(hasWords: !all.isEmpty)
            } else {
                columnHeader.padding(.top, Space.xl)
                list(shown)
            }
            Text(
                "Names, brands, jargon: words you add can be traced like any other. Sinea also learns words you write often; find them under Learned and forget any it picked up wrong."
            )
            .textRole(.caption)
            .foregroundStyle(Palette.Ink.tertiary)
            .padding(.top, Space.l)
            .padding(.horizontal, Space.s)
        }
        .padding(Metrics.Hub.contentInset)
        .frame(maxWidth: Metrics.Hub.contentMaxWidth + Metrics.Hub.contentInset.leading * 2, maxHeight: .infinity, alignment: .topLeading)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Palette.Surface.canvas)
        .searchable(text: $query, placement: .toolbar, prompt: "Search")
        .searchFocused($isSearchFocused)
        .hubShortcut("f") { isSearchFocused = true }
        .toolbar {
            ToolbarItem {
                Button("Add Word", systemImage: "plus", action: startAdding)
            }
            ToolbarItem {
                Menu("More", systemImage: "ellipsis") {
                    Button("Import Words…", action: importWords)
                    Button("Export Words…", action: exportWords).disabled(settings.customWords.isEmpty)
                }
            }
        }
        .destructiveConfirmation($confirmation)
        .onChange(of: tab) {
            selection = []
            if tab == .learned { newWord = nil }
        }
    }

    private var columnHeader: some View {
        VStack(spacing: Space.s) {
            HStack(spacing: 0) {
                headerButton("Word", order: .name).frame(maxWidth: .infinity, alignment: .leading)
                headerButton("Uses", order: .uses).frame(width: WordRow.usesWidth, alignment: .trailing)
                if tab == .yours {
                    headerButton("Added", order: .added).frame(width: WordRow.addedWidth, alignment: .trailing)
                }
                Color.clear.frame(width: WordRow.actionWidth, height: 1)
            }
            .padding(.horizontal, Space.s)
            Rectangle().fill(Palette.Line.separator).frame(height: 1)
        }
    }

    private func headerButton(_ title: String, order: WordOrder) -> some View {
        Button(title) { self.order = order }
            .buttonStyle(.plain)
            .textRole(.captionStrong)
            .foregroundStyle(self.order == order ? Palette.Ink.secondary : Palette.Ink.tertiary)
            .accessibilityAddTraits(self.order == order ? .isSelected : [])
            .accessibilityHint("Sorts the list")
    }

    private func list(_ entries: [DictionaryEntry]) -> some View {
        List(selection: $selection) {
            if newWord != nil {
                addRow
            }
            ForEach(entries) { entry in
                WordRow(
                    entry: entry, showsAdded: tab == .yours, actionTitle: tab == .yours ? "Remove" : "Forget", today: .now
                ) { remove([entry.word]) }
                .tag(entry.word)
                .contextMenu { menu(for: entry.word) }
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .environment(\.defaultMinListRowHeight, 34)
        .onDeleteCommand { removeSelection() }
    }

    private var addRow: some View {
        let binding = Binding(get: { newWord ?? "" }, set: { newWord = $0 })
        let problem = DictionaryList.problem(adding: binding.wrappedValue, to: settings.customWords)
        return VStack(alignment: .leading, spacing: Space.xs) {
            TextField("New word", text: binding)
                .textFieldStyle(.roundedBorder)
                .focused($isAddingFocused)
                .onSubmit {
                    let word = binding.wrappedValue.trimmingCharacters(in: .whitespacesAndNewlines)
                    guard problem == nil, !word.isEmpty else { return }
                    settings.addCustomWord(word)
                    newWord = nil
                }
                .onExitCommand { newWord = nil }
            if let problem {
                Label(problem, systemImage: Symbol.missing)
                    .textRole(.caption)
                    .foregroundStyle(Palette.Signal.warning)
            }
        }
        .padding(.vertical, Space.xs)
        .selectionDisabled()
    }

    @ViewBuilder
    private func menu(for word: String) -> some View {
        Button("Copy") {
            NSPasteboard.general.clearContents()
            NSPasteboard.general.setString(word, forType: .string)
        }
        if tab == .learned {
            Button("Move to Your Words") { settings.addCustomWord(word) }
        }
        Divider()
        Button(tab == .yours ? "Remove" : "Forget") { remove(selection.contains(word) ? Array(selection) : [word]) }
    }

    @ViewBuilder
    private func emptyState(hasWords: Bool) -> some View {
        Group {
            if hasWords {
                ContentUnavailableView.search(text: query)
            } else if tab == .yours {
                ContentUnavailableView {
                    Text("No words yet").textRole(.title).foregroundStyle(Palette.Ink.primary)
                } description: {
                    Text("Add names, brands and jargon so Sinea recognises them when you trace them.")
                } actions: {
                    Button("Add Word", action: startAdding).buttonStyle(.borderedProminent)
                }
            } else {
                ContentUnavailableView {
                    Text("Nothing learned yet").textRole(.title).foregroundStyle(Palette.Ink.primary)
                } description: {
                    Text("Words you use often appear here as Sinea learns them.")
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func startAdding() {
        tab = .yours
        query = ""
        newWord = ""
        isAddingFocused = true
    }

    private func removeSelection() {
        guard !selection.isEmpty else { return }
        remove(Array(selection))
    }

    private func remove(_ words: [String]) {
        guard words.count > 1 else { return perform(removing: words) }
        let forgetting = tab == .learned
        confirmation = DestructiveConfirmation(
            title: forgetting ? "Forget \(words.count) words?" : "Remove \(words.count) words?",
            message: forgetting
                ? "Sinea will learn them again if you keep writing them."
                : "Sinea will no longer recognise them, unless they’re common words.",
            verb: forgetting ? "Forget" : "Remove"
        ) { perform(removing: words) }
    }

    private func perform(removing words: [String]) {
        if tab == .yours {
            words.forEach(settings.removeCustomWord)
        } else {
            personal.forget(words)
        }
        selection.subtract(words)
    }

    private func importWords() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.plainText]
        panel.message = "Choose a text file with one word per line."
        NSApp.activate()
        guard panel.runModal() == .OK, let url = panel.url, let text = try? String(contentsOf: url, encoding: .utf8) else { return }
        DictionaryList.importedWords(from: text).forEach { settings.addCustomWord($0) }
        tab = .yours
    }

    private func exportWords() {
        let panel = NSSavePanel()
        panel.nameFieldStringValue = "Sinea Words.txt"
        panel.allowedContentTypes = [.plainText]
        NSApp.activate()
        guard panel.runModal() == .OK, let url = panel.url else { return }
        try? DictionaryList.exported(settings.customWords).write(to: url, atomically: true, encoding: .utf8)
    }
}
