import SwiftUI

struct EntryEditor<Fields: View>: View {
    let problem: String?
    let hint: String
    let saveTitle: String
    let canSave: Bool
    let save: () -> Void
    let cancel: () -> Void
    @ViewBuilder let fields: Fields

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Radius.row, style: .continuous)
        VStack(alignment: .leading, spacing: Space.s) {
            fields
            HStack(spacing: Space.s) {
                Group {
                    if let problem {
                        Label(problem, systemImage: Symbol.missing).foregroundStyle(Palette.Signal.warning)
                    } else {
                        Text(hint).foregroundStyle(Palette.Ink.tertiary)
                    }
                }
                .textRole(.caption)
                .lineLimit(1)
                Spacer(minLength: Space.s)
                Button("Cancel", action: cancel)
                    .buttonStyle(.pill(.quiet, size: .small))
                Button(saveTitle, action: save)
                    .buttonStyle(.pill(.primary, size: .small))
                    .disabled(!canSave)
            }
        }
        .padding(Space.s)
        .background(shape.fill(Palette.Signal.accentWash))
        .overlay(shape.strokeBorder(Palette.Signal.accent.opacity(0.35), lineWidth: 1))
        .onExitCommand(perform: cancel)
        .accessibilityElement(children: .contain)
    }
}
