import SwiftUI

struct TextShortcutEditor: View {
    @State var draft: TextShortcutDraft
    let settings: SettingsStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        let problem = draft.problem(among: settings.textShortcuts)
        VStack(alignment: .leading, spacing: Space.l) {
            Text(draft.original == nil ? "New Text Shortcut" : "Edit Text Shortcut")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Palette.Ink.primary)
            VStack(alignment: .leading, spacing: Space.xs) {
                Text("Shortcut").textRole(.callout).foregroundStyle(Palette.Ink.secondary)
                TextField("Shortcut", text: $draft.trigger, prompt: Text("addr"))
                    .textFieldStyle(.roundedBorder)
                    .font(TextRole.literal.font)
                    .labelsHidden()
                if let problem {
                    Label(problem, systemImage: Symbol.missing)
                        .textRole(.caption)
                        .foregroundStyle(Palette.Signal.warning)
                }
            }
            VStack(alignment: .leading, spacing: Space.xs) {
                Text("Replace with").textRole(.callout).foregroundStyle(Palette.Ink.secondary)
                TextEditor(text: $draft.expansion)
                    .font(TextRole.body.font)
                    .scrollContentBackground(.hidden)
                    .padding(Space.xs)
                    .frame(height: 88)
                    .background(RoundedRectangle(cornerRadius: Radius.control, style: .continuous).fill(Palette.Surface.card))
                    .overlay(alignment: .topLeading) {
                        if draft.expansion.isEmpty {
                            Text("12 rue des Lilas, 75011 Paris")
                                .textRole(.body)
                                .foregroundStyle(Palette.Ink.tertiary)
                                .padding(.horizontal, Space.s + 1)
                                .padding(.vertical, Space.xs)
                                .allowsHitTesting(false)
                        }
                    }
                    .overlay(
                        RoundedRectangle(cornerRadius: Radius.control, style: .continuous).strokeBorder(Palette.Line.control, lineWidth: 1)
                    )
                    .accessibilityLabel("Replace with")
            }
            HStack {
                Spacer()
                Button("Cancel", role: .cancel) { dismiss() }
                    .keyboardShortcut(.cancelAction)
                    .buttonStyle(.pill(.quiet))
                Button(draft.original == nil ? "Add Shortcut" : "Save") {
                    draft.save(into: settings)
                    dismiss()
                }
                .keyboardShortcut(.defaultAction)
                .buttonStyle(.pill(.primary))
                .disabled(!draft.canSave(among: settings.textShortcuts))
            }
        }
        .padding(Space.xl)
        .frame(width: 420)
        .background(Palette.Surface.panel)
    }
}
