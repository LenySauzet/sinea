import SineaCore
import SwiftUI

struct TextShortcutRow: View {
    let shortcut: TextShortcut
    var isSelected = false
    var isFocused = false
    let copy: () -> Void
    let edit: () -> Void
    let remove: () -> Void

    var body: some View {
        RevealRow(isSelected: isSelected, isFocused: isFocused) {
            HStack(spacing: Space.m) {
                KeyChip(shortcut.trigger, role: .literal)
                Image(systemName: "arrow.right")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Palette.Ink.tertiary)
                Text(shortcut.expansion.split(whereSeparator: \.isNewline).first.map(String.init) ?? "")
                    .font(.system(size: 13))
                    .foregroundStyle(Palette.Ink.primary)
                    .lineLimit(1)
                    .truncationMode(.tail)
            }
        } actions: {
            CopyButton(shortcut.expansion, name: shortcut.trigger)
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
        .accessibilityLabel("\(shortcut.trigger), replaced with \(shortcut.expansion)")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityAction(named: "Copy Text", copy)
        .accessibilityAction(named: "Edit", edit)
        .accessibilityAction(named: "Remove", remove)
    }
}
