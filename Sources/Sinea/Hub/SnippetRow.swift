import SineaCore
import SwiftUI

struct SnippetRow: View {
    let snippet: Snippet
    var isSelected = false
    var isFocused = false
    let copy: () -> Void
    let edit: () -> Void
    let remove: () -> Void

    var body: some View {
        RevealRow(isSelected: isSelected, isFocused: isFocused) {
            HStack(spacing: Space.m) {
                KeyChip(snippet.trigger, role: .literal)
                Image(systemName: "arrow.right")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Palette.Ink.tertiary)
                Text(snippet.expansion.split(whereSeparator: \.isNewline).first.map(String.init) ?? "")
                    .font(.system(size: 13))
                    .foregroundStyle(Palette.Ink.primary)
                    .lineLimit(1)
                    .truncationMode(.tail)
            }
        } actions: {
            CopyButton(snippet.expansion, name: snippet.trigger)
            Button(action: edit) {
                Image(systemName: "pencil")
            }
            .buttonStyle(.icon())
            .richTooltip("Edit")
            .accessibilityLabel("Edit")
            Button("Remove", action: remove)
                .buttonStyle(.pill(.ghost, size: .small))
        } values: {
            EmptyView()
        }
        .frame(minHeight: 44)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(snippet.trigger), replaced with \(snippet.expansion)")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityAction(named: "Copy Text", copy)
        .accessibilityAction(named: "Edit", edit)
        .accessibilityAction(named: "Remove", remove)
    }
}
