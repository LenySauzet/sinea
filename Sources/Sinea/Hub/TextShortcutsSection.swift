import SineaCore
import SwiftUI

struct TextShortcutsSection: View {

    @Bindable var model: HubModel
    @Bindable var settings: SettingsStore
    @State private var query = ""
    @State private var draft: TextShortcutDraft?
    @State private var selection = Set<String>()
    @State private var confirmation: DestructiveConfirmation?
    @FocusState private var isSearchFocused: Bool
    @FocusState private var isListFocused: Bool
    @Environment(ToastHost.self) private var toasts: ToastHost?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var shown: [TextShortcut] {
        let query = query.trimmingCharacters(in: .whitespaces)
        guard !query.isEmpty else { return settings.textShortcuts }
        return settings.textShortcuts.filter {
            $0.trigger.localizedStandardContains(query) || $0.expansion.localizedStandardContains(query)
        }
    }

    var body: some View {
        let shown = shown
        HubPage {
            PageHeader("Text Shortcuts", subtitle: "Trace or type a short word, and Sinea replaces it when you send.") {
                Button {
                    draft = TextShortcutDraft()
                } label: {
                    Label("Add Shortcut", systemImage: "plus")
                }
                .buttonStyle(.pill(.primary))
            }
            .pageEntrance(0)
            Banner(
                mood: HubSection.textShortcuts.mood, headline: "Short words, *long texts.*",
                message: "An address, a signature, a link you paste all day: give it a shortcut and trace that instead.",
                chips: ["addr → 12 rue des Lilas", "sig → your signature"]
            )
            .pageEntrance(1)
            if !settings.textShortcuts.isEmpty {
                HStack {
                    Text(DisplayFormat.counted(settings.textShortcuts.count, "shortcut", "shortcuts"))
                        .textRole(.callout)
                        .foregroundStyle(Palette.Ink.secondary)
                    Spacer()
                    SearchField(prompt: "Search shortcuts", text: $query, isFocused: $isSearchFocused)
                }
                .pageEntrance(2)
            }
            listCard(shown).pageEntrance(3)
        }
        .hubShortcut("f") { isSearchFocused = true }
        .sheet(item: $draft) { draft in
            TextShortcutEditor(draft: draft, settings: settings)
        }
        .destructiveConfirmation($confirmation)
    }

    private func listCard(_ shortcuts: [TextShortcut]) -> some View {
        LazyVStack(spacing: 2) {
            if shortcuts.isEmpty {
                emptyState
            }
            ForEach(shortcuts) { shortcut in
                let isSelected = selection.contains(shortcut.trigger)
                TextShortcutRow(
                    shortcut: shortcut, isSelected: isSelected, isFocused: isListFocused && isSelected && selection.count == 1,
                    copy: { copy(shortcut) }, edit: { draft = TextShortcutDraft(editing: shortcut) }, remove: { remove([shortcut]) }
                )
                .onTapGesture(count: 2) { draft = TextShortcutDraft(editing: shortcut) }
                .onTapGesture { select(shortcut.trigger) }
                .contextMenu {
                    Button("Edit…") { draft = TextShortcutDraft(editing: shortcut) }
                    Button("Copy Text") { copy(shortcut) }
                    Divider()
                    Button("Remove") { remove(selection.contains(shortcut.trigger) ? selected : [shortcut]) }
                }
            }
        }
        .animation(Motion.adaptive(Motion.resort, reduceMotion: reduceMotion), value: shortcuts)
        .padding(6)
        .focusable()
        .focused($isListFocused)
        .focusEffectDisabled()
        .onMoveCommand { move($0, in: shortcuts) }
        .onDeleteCommand { if !selected.isEmpty { remove(selected) } }
        .ribbonFlourish(settings.textShortcuts.isEmpty)
        .cardSurface()
    }

    private var selected: [TextShortcut] {
        settings.textShortcuts.filter { selection.contains($0.trigger) }
    }

    @ViewBuilder
    private var emptyState: some View {
        VStack(spacing: Space.s) {
            if settings.textShortcuts.isEmpty {
                Text("No shortcuts yet").displayRole(.panel).foregroundStyle(Palette.Ink.primary)
                Text("Add one with a short word, like “addr”, and the text it stands for.")
                    .textRole(.callout)
                    .foregroundStyle(Palette.Ink.secondary)
                Button {
                    draft = TextShortcutDraft()
                } label: {
                    Label("Add Shortcut", systemImage: "plus")
                }
                .buttonStyle(.pill(.primary))
                .padding(.top, Space.m)
            } else {
                Text("No shortcuts match “\(query.trimmingCharacters(in: .whitespaces))”")
                    .textRole(.headline)
                    .foregroundStyle(Palette.Ink.primary)
                Text("Search looks in shortcuts and in their text.").textRole(.callout).foregroundStyle(Palette.Ink.secondary)
            }
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .padding(.vertical, settings.textShortcuts.isEmpty ? DictionarySection.welcomePadding : 36)
    }

    private func select(_ trigger: String) {
        isListFocused = true
        if NSEvent.modifierFlags.contains(.command) {
            if selection.contains(trigger) { selection.remove(trigger) } else { selection.insert(trigger) }
        } else {
            selection = [trigger]
        }
    }

    private func move(_ direction: MoveCommandDirection, in shortcuts: [TextShortcut]) {
        guard !shortcuts.isEmpty, direction == .up || direction == .down else { return }
        let current = shortcuts.firstIndex { selection.contains($0.trigger) }
        let next: Int
        switch (current, direction) {
        case (nil, .up): next = shortcuts.count - 1
        case (nil, _): next = 0
        case (let index?, .up): next = max(index - 1, 0)
        case (let index?, _): next = min(index + 1, shortcuts.count - 1)
        }
        selection = [shortcuts[next].trigger]
    }

    private func copy(_ shortcut: TextShortcut) {
        NSPasteboard.general.replaceContents(with: shortcut.expansion)
        toasts?.show(Toast("Copied “\(shortcut.trigger)”"))
    }

    private func remove(_ removed: [TextShortcut]) {
        guard removed.count > 1 else { return perform(removing: removed) }
        confirmation = DestructiveConfirmation(
            title: "Remove \(DisplayFormat.counted(removed.count, "shortcut", "shortcuts"))?",
            message: "Sinea will no longer replace them when you send.", verb: "Remove"
        ) { perform(removing: removed) }
    }

    private func perform(removing removed: [TextShortcut]) {
        removed.forEach(settings.removeTextShortcut)
        selection.subtract(removed.map(\.trigger))
        let name = removed.count == 1 ? "“\(removed[0].trigger)”" : DisplayFormat.counted(removed.count, "shortcut", "shortcuts")
        toasts?.show(
            Toast(
                "Removed \(name)", symbol: "trash.circle.fill",
                action: Toast.Action(title: "Undo") { [settings] in
                    for shortcut in removed { settings.addTextShortcut(trigger: shortcut.trigger, expansion: shortcut.expansion) }
                }))
    }
}
