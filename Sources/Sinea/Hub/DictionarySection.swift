import SwiftUI
import UniformTypeIdentifiers

struct DictionarySection: View {
    @Bindable var model: HubModel
    @Bindable var settings: SettingsStore
    let personal: PersonalStore
    @State private var tab = DictionaryTab.yours
    @State private var order = WordOrder.name
    @State private var query = ""
    @State private var selection = Set<String>()
    @State private var draft: WordDraft?
    @State private var confirmation: DestructiveConfirmation?
    @State private var showsMore = false
    @FocusState private var isSearchFocused: Bool
    @FocusState private var isListFocused: Bool
    @Environment(ToastHost.self) private var toasts: ToastHost?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var yourWords: [DictionaryEntry] {
        DictionaryList.yourWords(settings.customWords, dates: settings.customWordDates, counts: personal.wordCounts)
    }

    private var learnedWords: [DictionaryEntry] {
        DictionaryList.learned(personal.familiarWords, counts: personal.wordCounts, excluding: settings.customWords)
    }

    private var effectiveOrder: WordOrder {
        tab == .learned && order == .added ? .name : order
    }

    var body: some View {
        let yours = yourWords
        let learned = learnedWords
        let all = tab == .yours ? yours : learned
        let shown = DictionaryList.arranged(all, matching: query, by: effectiveOrder)
        HubPage(width: .centered) {
            PageHeader("Dictionary", subtitle: "Names, brands and jargon Sinea should recognise when you trace them.") {
                moreMenu
                Button(action: startAdding) {
                    Label("Add Word", systemImage: "plus")
                }
                .buttonStyle(.pill(.primary))
            }
            Banner(
                plate: .dictionary, headline: "Teach Sinea *your words.*",
                message: "Add a word once, then trace it like any other. Sinea also learns the words you write often.",
                chips: ["Figma", "Kubernetes", "Montréal", "SwiftUI"]
            )
            HStack(spacing: Space.m) {
                SlidingSegment(
                    label: "Words", selection: $tab, options: [.yours, .learned], title: { $0 == .yours ? "Your Words" : "Learned" },
                    count: { $0 == .yours ? yours.count : learned.count })
                Spacer()
                SearchField(prompt: "Search \(DisplayFormat.words(all.count))", text: $query, isFocused: $isSearchFocused)
            }
            listCard(shown, hasWords: !all.isEmpty)
        }
        .hubShortcut("f") { isSearchFocused = true }
        .hubShortcut("n", action: startAdding)
        .destructiveConfirmation($confirmation)
        .onChange(of: tab) {
            selection = []
            if tab == .learned { draft = nil }
        }
        .onChange(of: model.pendingAdd, initial: true) {
            guard model.pendingAdd == .dictionary else { return }
            model.pendingAdd = nil
            startAdding()
        }
    }

    private var moreMenu: some View {
        Button {
            showsMore.toggle()
        } label: {
            Image(systemName: "ellipsis")
        }
        .buttonStyle(.pill(.ghost))
        .fixedSize()
        .richTooltip("Import and export", isEnabled: !showsMore)
        .accessibilityLabel("More")
        .hubPopover(isPresented: $showsMore, label: "More") {
            HubMenu(items: moreItems) { showsMore = false }
        }
    }

    private var moreItems: [MenuItem] {
        [
            MenuItem(id: "import", title: "Import Words…", kind: .action(importWords)),
            MenuItem(id: "export", title: "Export Words…", isEnabled: !settings.customWords.isEmpty, kind: .action(exportWords)),
        ]
    }

    private func listCard(_ entries: [DictionaryEntry], hasWords: Bool) -> some View {
        VStack(spacing: 0) {
            VStack(spacing: 0) {
                HStack(spacing: 0) {
                    ColumnHeader(title: "Word", isActive: effectiveOrder == .name) { order = .name }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    ColumnHeader(title: "Uses", isActive: effectiveOrder == .uses) { order = .uses }
                        .frame(width: WordRow.usesWidth, alignment: .trailing)
                    if tab == .yours {
                        ColumnHeader(title: "Added", isActive: effectiveOrder == .added) { order = .added }
                            .frame(width: WordRow.addedWidth, alignment: .trailing)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                rows(entries, hasWords: hasWords)
            }
            .id(tab)
            .transition(.swap(reduceMotion: reduceMotion))
        }
        .ribbonFlourish(!hasWords && draft == nil)
        .cardSurface()
    }

    private func rows(_ entries: [DictionaryEntry], hasWords: Bool) -> some View {
        LazyVStack(spacing: 2) {
            if draft?.original == nil, draft != nil {
                editor.transition(.row(reduceMotion: reduceMotion))
            }
            if entries.isEmpty && draft == nil {
                emptyState(hasWords: hasWords)
            }
            ForEach(entries) { entry in
                Group {
                    if draft?.original == entry.word {
                        editor
                    } else {
                        row(entry, in: entries)
                    }
                }
                .transition(.row(reduceMotion: reduceMotion))
            }
        }
        .animation(Motion.adaptive(Motion.layout, reduceMotion: reduceMotion), value: entries)
        .padding(.horizontal, 6)
        .padding(.bottom, 6)
        .focusable()
        .focused($isListFocused)
        .onChange(of: isListFocused) { if !isListFocused { selection = [] } }
        .onClickOutside {
            selection = []
            isListFocused = false
        }
        .focusEffectDisabled()
        .onMoveCommand { move($0, in: entries) }
        .onDeleteCommand { removeSelection() }
        .onCopyCommand {
            selection.isEmpty ? [] : [NSItemProvider(object: selectedWords(in: entries).joined(separator: "\n") as NSString)]
        }
    }

    private func row(_ entry: DictionaryEntry, in entries: [DictionaryEntry]) -> some View {
        let isSelected = selection.contains(entry.word)
        return WordRow(
            entry: entry, showsAdded: tab == .yours, actionTitle: tab == .yours ? "Remove" : "Forget", today: .now,
            isSelected: isSelected, isFocused: isListFocused && isSelected && selection.count == 1,
            copy: { copy(entry.word) }, action: { remove([entry.word]) }
        )
        .onTapGesture(count: 2) { if tab == .yours { startEditing(entry.word) } }
        .simultaneousGesture(TapGesture().onEnded { select(entry.word) })
        .contextMenu { menu(for: entry.word) }
    }

    @ViewBuilder
    private var editor: some View {
        if let current = draft {
            let binding = Binding {
                draft ?? current
            } set: {
                if draft != nil { draft = $0 }
            }
            WordEditor(draft: binding, words: settings.customWords, save: saveDraft, cancel: cancelEditing)
        }
    }

    @ViewBuilder
    private func emptyState(hasWords: Bool) -> some View {
        if hasWords {
            VStack(spacing: Space.s) {
                Text("No words match “\(query.trimmingCharacters(in: .whitespaces))”")
                    .textRole(.headline)
                    .foregroundStyle(Palette.Ink.primary)
                Text("Check the spelling, or search the other list.").textRole(.callout).foregroundStyle(Palette.Ink.secondary)
            }
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 36)
        } else if tab == .yours {
            EmptyHero(title: "No words yet", caption: "Add names, brands and jargon so Sinea recognises them when you trace them.") {
                Button(action: startAdding) {
                    Label("Add Word", systemImage: "plus")
                }
                .buttonStyle(.pill(.primary))
                Button("Import Words…", action: importWords)
                    .buttonStyle(.pill(.ghost))
            }
        } else {
            EmptyHero(title: "Nothing learned yet", caption: "Words you use often appear here as Sinea learns them.") {}
        }
    }

    @ViewBuilder
    private func menu(for word: String) -> some View {
        Button("Copy") { copy(word) }
        if tab == .yours {
            Button("Edit…") { startEditing(word) }
        } else {
            Button("Move to Your Words") { settings.addCustomWord(word) }
        }
        Divider()
        Button(tab == .yours ? "Remove" : "Forget") { remove(selection.contains(word) ? Array(selection) : [word]) }
    }

    private func select(_ word: String) {
        isListFocused = true
        if NSEvent.modifierFlags.contains(.command) {
            if selection.contains(word) { selection.remove(word) } else { selection.insert(word) }
        } else {
            selection = [word]
        }
    }

    private func move(_ direction: MoveCommandDirection, in entries: [DictionaryEntry]) {
        guard !entries.isEmpty, direction == .up || direction == .down else { return }
        let current = entries.firstIndex { selection.contains($0.word) }
        let next: Int
        switch (current, direction) {
        case (nil, .up): next = entries.count - 1
        case (nil, _): next = 0
        case (let index?, .up): next = max(index - 1, 0)
        case (let index?, _): next = min(index + 1, entries.count - 1)
        }
        selection = [entries[next].word]
    }

    private func selectedWords(in entries: [DictionaryEntry]) -> [String] {
        entries.map(\.word).filter(selection.contains)
    }

    private func copy(_ word: String) {
        NSPasteboard.general.replaceContents(with: word)
        toasts?.show(Toast("Copied “\(word)”"))
    }

    private func startAdding() {
        tab = .yours
        query = ""
        withAnimation(Motion.adaptive(Motion.layout, reduceMotion: reduceMotion)) { draft = WordDraft() }
    }

    private func startEditing(_ word: String) {
        selection = [word]
        withAnimation(Motion.adaptive(Motion.layout, reduceMotion: reduceMotion)) { draft = WordDraft(editing: word) }
    }

    private func cancelEditing() {
        withAnimation(Motion.adaptive(Motion.layout, reduceMotion: reduceMotion)) { draft = nil }
    }

    private func saveDraft() {
        guard let draft else { return }
        withAnimation(Motion.adaptive(Motion.layout, reduceMotion: reduceMotion)) {
            guard let word = draft.save(into: settings) else { return }
            self.draft = nil
            selection = [word]
            isListFocused = true
            guard draft.original == nil else { return }
            toasts?.show(
                Toast("Added “\(word)”", action: Toast.Action(title: "Undo") { [settings] in settings.removeCustomWord(word) }))
        }
    }

    private func removeSelection() {
        guard !selection.isEmpty else { return }
        remove(Array(selection))
    }

    private func remove(_ words: [String]) {
        guard words.count > 1 else { return perform(removing: words) }
        let forgetting = tab == .learned
        confirmation = DestructiveConfirmation(
            title: "\(forgetting ? "Forget" : "Remove") \(DisplayFormat.words(words.count))?",
            message: forgetting
                ? "Sinea will learn them again if you keep writing them."
                : "Sinea will no longer recognise them, unless they’re common words.",
            verb: forgetting ? "Forget" : "Remove"
        ) { perform(removing: words) }
    }

    private func perform(removing words: [String]) {
        let name = words.count == 1 ? "“\(words[0])”" : DisplayFormat.words(words.count)
        if tab == .yours {
            let dates = settings.customWordDates
            words.forEach(settings.removeCustomWord)
            toasts?.show(
                Toast(
                    "Removed \(name)", symbol: "trash.circle.fill",
                    action: Toast.Action(title: "Undo") { [settings] in
                        for word in words { settings.addCustomWord(word, at: dates[word] ?? .now) }
                    }))
        } else {
            let snapshot = personal.model
            personal.forget(words)
            toasts?.show(
                Toast(
                    "Forgot \(name)", symbol: "trash.circle.fill",
                    action: Toast.Action(title: "Undo") { [personal] in personal.restore(snapshot) }))
        }
        selection.subtract(words)
    }

    private func importWords() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.plainText]
        panel.message = "Choose a text file with one word per line."
        NSApp.activate()
        guard panel.runModal() == .OK, let url = panel.url, let text = try? String(contentsOf: url, encoding: .utf8) else { return }
        let words = DictionaryList.importedWords(from: text).filter { !settings.customWords.contains($0) }
        words.forEach { settings.addCustomWord($0) }
        tab = .yours
        if !words.isEmpty { toasts?.show(Toast("Imported \(DisplayFormat.words(words.count))")) }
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
