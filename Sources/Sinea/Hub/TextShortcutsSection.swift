import SineaCore
import SwiftUI

struct TextShortcutsSection: View {
    @Bindable var settings: SettingsStore
    @State private var query = ""
    @State private var draft: TextShortcutDraft?
    @State private var selection = Set<String>()
    @State private var confirmation: DestructiveConfirmation?
    @FocusState private var isSearchFocused: Bool

    private var shown: [TextShortcut] {
        let query = query.trimmingCharacters(in: .whitespaces)
        guard !query.isEmpty else { return settings.textShortcuts }
        return settings.textShortcuts.filter {
            $0.trigger.localizedStandardContains(query) || $0.expansion.localizedStandardContains(query)
        }
    }

    var body: some View {
        let shown = shown
        Group {
            if settings.textShortcuts.isEmpty {
                ContentUnavailableView {
                    Text("No shortcuts yet").textRole(.title).foregroundStyle(Palette.Ink.primary)
                } description: {
                    Text("Trace or type a short word and Sinea replaces it with longer text, like an address or a signature.")
                } actions: {
                    Button("Add Shortcut") { draft = TextShortcutDraft() }.buttonStyle(.borderedProminent)
                }
            } else {
                VStack(alignment: .leading, spacing: 0) {
                    if shown.isEmpty {
                        ContentUnavailableView.search(text: query).frame(maxHeight: .infinity)
                    } else {
                        List(selection: $selection) {
                            ForEach(shown) { shortcut in
                                TextShortcutRow(shortcut: shortcut) {
                                    draft = TextShortcutDraft(editing: shortcut)
                                } remove: {
                                    settings.removeTextShortcut(shortcut)
                                }
                                .tag(shortcut.trigger)
                                .contextMenu {
                                    Button("Edit…") { draft = TextShortcutDraft(editing: shortcut) }
                                    Button("Copy Text") {
                                        NSPasteboard.general.clearContents()
                                        NSPasteboard.general.setString(shortcut.expansion, forType: .string)
                                    }
                                    Divider()
                                    Button("Remove") { settings.removeTextShortcut(shortcut) }
                                }
                            }
                        }
                        .listStyle(.plain)
                        .scrollContentBackground(.hidden)
                        .environment(\.defaultMinListRowHeight, 44)
                        .onDeleteCommand(perform: removeSelection)
                    }
                    Text("Trace or type the shortcut, and Sinea replaces it when you send.")
                        .textRole(.caption)
                        .foregroundStyle(Palette.Ink.tertiary)
                        .padding(.top, Space.l)
                        .padding(.horizontal, Space.s)
                }
                .padding(Metrics.Hub.contentInset)
                .frame(maxWidth: Metrics.Hub.contentMaxWidth + Metrics.Hub.contentInset.leading * 2, alignment: .leading)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            }
        }
        .background(Palette.Surface.canvas)
        .searchable(text: $query, placement: .toolbar, prompt: "Search")
        .searchFocused($isSearchFocused)
        .hubShortcut("f") { isSearchFocused = true }
        .toolbar {
            ToolbarItem {
                Button("Add Shortcut", systemImage: "plus") { draft = TextShortcutDraft() }
            }
        }
        .sheet(item: $draft) { draft in
            TextShortcutEditor(draft: draft, settings: settings)
        }
        .destructiveConfirmation($confirmation)
    }

    private func removeSelection() {
        let removed = settings.textShortcuts.filter { selection.contains($0.trigger) }
        guard removed.count > 1 else { return removed.forEach(settings.removeTextShortcut) }
        confirmation = DestructiveConfirmation(
            title: "Remove \(removed.count) shortcuts?", message: "Sinea will no longer replace them when you send.", verb: "Remove"
        ) {
            removed.forEach(settings.removeTextShortcut)
            selection = []
        }
    }
}
