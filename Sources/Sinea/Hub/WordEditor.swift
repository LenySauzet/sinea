import SwiftUI

struct WordEditor: View {
    @Binding var draft: WordDraft
    let words: [String]
    let save: () -> Void
    let cancel: () -> Void
    @FocusState private var isFocused: Bool

    var body: some View {
        EntryEditor(
            problem: draft.problem(among: words), hint: "Return to save · Esc to cancel",
            saveTitle: draft.original == nil ? "Add Word" : "Save", canSave: draft.canSave(among: words), save: submit, cancel: cancel
        ) {
            TextField("Word", text: $draft.word, prompt: Text("New word").foregroundStyle(Palette.Ink.tertiary))
                .font(.system(size: 13, weight: .medium))
                .focused($isFocused)
                .onSubmit(submit)
                .modifier(EntryField(isFocused: isFocused))
        }
        .task { isFocused = true }
    }

    private func submit() {
        if draft.isBlank {
            cancel()
        } else if draft.canSave(among: words) {
            save()
        }
    }
}
