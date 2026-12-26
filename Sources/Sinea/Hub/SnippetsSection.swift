import SineaCore
import SwiftUI

struct SnippetsSection: View {
    @Bindable var model: HubModel
    @Bindable var settings: SettingsStore
    @State private var query = ""
    @State private var draft: SnippetDraft?
    @State private var selection = Set<String>()
    @State private var confirmation: DestructiveConfirmation?
    @FocusState private var isSearchFocused: Bool
    @FocusState private var isListFocused: Bool
    @Environment(ToastHost.self) private var toasts: ToastHost?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var shown: [Snippet] {
        let query = query.trimmingCharacters(in: .whitespaces)
        guard !query.isEmpty else { return settings.snippets }
        return settings.snippets.filter {
            $0.trigger.localizedStandardContains(query) || $0.expansion.localizedStandardContains(query)
        }
    }

    var body: some View {
        let shown = shown
        HubPage(width: .centered) {
            PageHeader("Snippets", subtitle: "Trace or type a short word, and Sinea replaces it when you send.") {
                Button(action: startAdding) {
                    Label("Add Snippet", systemImage: "plus")
                }
                .buttonStyle(.pill(.primary))
            }
            Banner(
                plate: .snippets, headline: "Short words, *long texts.*",
                message: "An address, a signature, a link you paste all day: give it a short word and trace that instead.",
                chips: ["addr → 12 rue des Lilas", "sig → your signature"]
            )
            if !settings.snippets.isEmpty {
                HStack {
                    Text(DisplayFormat.counted(settings.snippets.count, "snippet", "snippets"))
                        .textRole(.callout)
                        .foregroundStyle(Palette.Ink.secondary)
                    Spacer()
                    SearchField(prompt: "Search snippets", text: $query, isFocused: $isSearchFocused)
                }
            }
            listCard(shown)
        }
        .hubShortcut("f") { isSearchFocused = true }
        .hubShortcut("n", action: startAdding)
        .destructiveConfirmation($confirmation)
        .onChange(of: model.pendingAdd, initial: true) {
            guard model.pendingAdd == .snippets else { return }
            model.pendingAdd = nil
            startAdding()
        }
    }

    private func listCard(_ snippets: [Snippet]) -> some View {
        LazyVStack(spacing: 2) {
            if draft != nil && draft?.original == nil {
                editor.transition(.row(reduceMotion: reduceMotion))
            }
            if snippets.isEmpty && draft == nil {
                emptyState
            }
            ForEach(snippets) { snippet in
                Group {
                    if draft?.original == snippet {
                        editor
                    } else {
                        row(snippet)
                    }
                }
                .transition(.row(reduceMotion: reduceMotion))
            }
        }
        .animation(Motion.adaptive(Motion.layout, reduceMotion: reduceMotion), value: snippets)
        .padding(6)
        .focusable()
        .focused($isListFocused)
        .onChange(of: isListFocused) { if !isListFocused { selection = [] } }
        .onClickOutside {
            selection = []
            isListFocused = false
        }
        .focusEffectDisabled()
        .onMoveCommand { move($0, in: snippets) }
        .onDeleteCommand { if !selected.isEmpty { remove(selected) } }
        .ribbonFlourish(settings.snippets.isEmpty && draft == nil)
        .cardSurface()
    }

    private func row(_ snippet: Snippet) -> some View {
        let isSelected = selection.contains(snippet.trigger)
        return SnippetRow(
            snippet: snippet, isSelected: isSelected, isFocused: isListFocused && isSelected && selection.count == 1,
            copy: { copy(snippet) }, edit: { startEditing(snippet) }, remove: { remove([snippet]) }
        )
        .onTapGesture(count: 2) { startEditing(snippet) }
        .simultaneousGesture(TapGesture().onEnded { select(snippet.trigger) })
        .contextMenu {
            Button("Edit…") { startEditing(snippet) }
            Button("Copy Text") { copy(snippet) }
            Divider()
            Button("Remove") { remove(selection.contains(snippet.trigger) ? selected : [snippet]) }
        }
    }

    @ViewBuilder
    private var editor: some View {
        if let current = draft {
            let binding = Binding {
                draft ?? current
            } set: {
                if draft != nil { draft = $0 }
            }
            SnippetEditor(draft: binding, snippets: settings.snippets, save: saveDraft, cancel: cancelEditing)
        }
    }

    private var selected: [Snippet] {
        settings.snippets.filter { selection.contains($0.trigger) }
    }

    @ViewBuilder
    private var emptyState: some View {
        if settings.snippets.isEmpty {
            EmptyHero(title: "No snippets yet", caption: "Add one with a short word, like “addr”, and the text it stands for.") {
                Button(action: startAdding) {
                    Label("Add Snippet", systemImage: "plus")
                }
                .buttonStyle(.pill(.primary))
            }
        } else {
            VStack(spacing: Space.s) {
                Text("No snippets match “\(query.trimmingCharacters(in: .whitespaces))”")
                    .textRole(.headline)
                    .foregroundStyle(Palette.Ink.primary)
                Text("Search looks in snippets and in their text.").textRole(.callout).foregroundStyle(Palette.Ink.secondary)
            }
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 36)
        }
    }

    private func select(_ trigger: String) {
        isListFocused = true
        if NSEvent.modifierFlags.contains(.command) {
            if selection.contains(trigger) { selection.remove(trigger) } else { selection.insert(trigger) }
        } else {
            selection = [trigger]
        }
    }

    private func move(_ direction: MoveCommandDirection, in snippets: [Snippet]) {
        guard !snippets.isEmpty, direction == .up || direction == .down else { return }
        let current = snippets.firstIndex { selection.contains($0.trigger) }
        let next: Int
        switch (current, direction) {
        case (nil, .up): next = snippets.count - 1
        case (nil, _): next = 0
        case (let index?, .up): next = max(index - 1, 0)
        case (let index?, _): next = min(index + 1, snippets.count - 1)
        }
        selection = [snippets[next].trigger]
    }

    private func startAdding() {
        query = ""
        withAnimation(Motion.adaptive(Motion.layout, reduceMotion: reduceMotion)) { draft = SnippetDraft() }
    }

    private func startEditing(_ snippet: Snippet) {
        selection = [snippet.trigger]
        withAnimation(Motion.adaptive(Motion.layout, reduceMotion: reduceMotion)) { draft = SnippetDraft(editing: snippet) }
    }

    private func cancelEditing() {
        withAnimation(Motion.adaptive(Motion.layout, reduceMotion: reduceMotion)) { draft = nil }
    }

    private func saveDraft() {
        guard let draft else { return }
        withAnimation(Motion.adaptive(Motion.layout, reduceMotion: reduceMotion)) {
            guard let saved = draft.save(into: settings) else { return }
            self.draft = nil
            selection = [saved.trigger]
            isListFocused = true
            guard draft.original == nil else { return }
            toasts?.show(
                Toast("Added “\(saved.trigger)”", action: Toast.Action(title: "Undo") { [settings] in settings.removeSnippet(saved) }))
        }
    }

    private func copy(_ snippet: Snippet) {
        NSPasteboard.general.replaceContents(with: snippet.expansion)
        toasts?.show(Toast("Copied “\(snippet.trigger)”"))
    }

    private func remove(_ removed: [Snippet]) {
        guard removed.count > 1 else { return perform(removing: removed) }
        confirmation = DestructiveConfirmation(
            title: "Remove \(DisplayFormat.counted(removed.count, "snippet", "snippets"))?",
            message: "Sinea will no longer replace them when you send.", verb: "Remove"
        ) { perform(removing: removed) }
    }

    private func perform(removing removed: [Snippet]) {
        removed.forEach(settings.removeSnippet)
        selection.subtract(removed.map(\.trigger))
        let name = removed.count == 1 ? "“\(removed[0].trigger)”" : DisplayFormat.counted(removed.count, "snippet", "snippets")
        toasts?.show(
            Toast(
                "Removed \(name)", symbol: "trash.circle.fill",
                action: Toast.Action(title: "Undo") { [settings] in
                    for snippet in removed { settings.addSnippet(trigger: snippet.trigger, expansion: snippet.expansion) }
                }))
    }
}
