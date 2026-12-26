import SineaCore
import SwiftUI

struct SnippetEditor: View {
    private enum Field {
        case trigger
        case expansion
    }

    static let triggerWidth: CGFloat = 132

    @Binding var draft: SnippetDraft
    let snippets: [Snippet]
    let save: () -> Void
    let cancel: () -> Void
    @FocusState private var focus: Field?

    var body: some View {
        EntryEditor(
            problem: draft.problem(among: snippets), hint: "Return to save · ⌥Return for a new line · Esc to cancel",
            saveTitle: draft.original == nil ? "Add Snippet" : "Save", canSave: draft.canSave(among: snippets), save: submit,
            cancel: cancel
        ) {
            HStack(alignment: .firstTextBaseline, spacing: Space.s) {
                TextField("Trigger", text: $draft.trigger, prompt: Text("addr").foregroundStyle(Palette.Ink.tertiary))
                    .font(TextRole.literal.font)
                    .focused($focus, equals: .trigger)
                    .onSubmit(submit)
                    .modifier(EntryField(isFocused: focus == .trigger))
                    .frame(width: Self.triggerWidth)
                Image(systemName: "arrow.right")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Palette.Ink.tertiary)
                    .accessibilityHidden(true)
                TextField(
                    "Replace with", text: $draft.expansion,
                    prompt: Text("12 rue des Lilas, 75011 Paris").foregroundStyle(Palette.Ink.tertiary), axis: .vertical
                )
                .lineLimit(1...6)
                .font(TextRole.body.font)
                .focused($focus, equals: .expansion)
                .onSubmit(submit)
                .modifier(EntryField(isFocused: focus == .expansion))
            }
        }
        .task { focus = draft.original == nil ? .trigger : .expansion }
    }

    private func submit() {
        if !draft.hasTrigger && !draft.hasExpansion {
            cancel()
        } else if draft.canSave(among: snippets) {
            save()
        } else if !draft.hasTrigger {
            focus = .trigger
        } else if !draft.hasExpansion {
            focus = .expansion
        }
    }
}
