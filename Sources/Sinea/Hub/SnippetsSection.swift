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
                Button {
                    draft = SnippetDraft()
                } label: {
                    Label("Add Snippet", systemImage: "plus")
                }
                .buttonStyle(.pill(.primary))
            }
            .pageEntrance(0)
            Banner(
                plate: .snippets, headline: "Short words, *long texts.*",
                message: "An address, a signature, a link you paste all day: give it a short word and trace that instead.",
                chips: ["addr → 12 rue des Lilas", "sig → your signature"]
            )
            .pageEntrance(1)
            if !settings.snippets.isEmpty {
                HStack {
                    Text(DisplayFormat.counted(settings.snippets.count, "snippet", "snippets"))
                        .textRole(.callout)
                        .foregroundStyle(Palette.Ink.secondary)
                    Spacer()
                    SearchField(prompt: "Search snippets", text: $query, isFocused: $isSearchFocused)
                }
                .pageEntrance(2)
            }
            listCard(shown).pageEntrance(3)
        }
        .hubShortcut("f") { isSearchFocused = true }
        .sheet(item: $draft) { draft in
            SnippetEditor(draft: draft, settings: settings)
        }
        .destructiveConfirmation($confirmation)
    }

    private func listCard(_ snippets: [Snippet]) -> some View {
        LazyVStack(spacing: 2) {
            if snippets.isEmpty {
                emptyState
            }
            ForEach(snippets) { snippet in
                let isSelected = selection.contains(snippet.trigger)
                SnippetRow(
                    snippet: snippet, isSelected: isSelected, isFocused: isListFocused && isSelected && selection.count == 1,
                    copy: { copy(snippet) }, edit: { draft = SnippetDraft(editing: snippet) }, remove: { remove([snippet]) }
                )
                .onTapGesture(count: 2) { draft = SnippetDraft(editing: snippet) }
                .onTapGesture { select(snippet.trigger) }
                .contextMenu {
                    Button("Edit…") { draft = SnippetDraft(editing: snippet) }
                    Button("Copy Text") { copy(snippet) }
                    Divider()
                    Button("Remove") { remove(selection.contains(snippet.trigger) ? selected : [snippet]) }
                }
            }
        }
        .animation(Motion.adaptive(Motion.resort, reduceMotion: reduceMotion), value: snippets)
        .padding(6)
        .focusable()
        .focused($isListFocused)
        .focusEffectDisabled()
        .onMoveCommand { move($0, in: snippets) }
        .onDeleteCommand { if !selected.isEmpty { remove(selected) } }
        .ribbonFlourish(settings.snippets.isEmpty)
        .cardSurface()
    }

    private var selected: [Snippet] {
        settings.snippets.filter { selection.contains($0.trigger) }
    }

    @ViewBuilder
    private var emptyState: some View {
        if settings.snippets.isEmpty {
            EmptyHero(title: "No snippets yet", caption: "Add one with a short word, like “addr”, and the text it stands for.") {
                Button {
                    draft = SnippetDraft()
                } label: {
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
