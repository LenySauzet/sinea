import SineaCore
import SwiftUI

struct TextShortcutRow: View {
    let shortcut: TextShortcut
    let edit: () -> Void
    let remove: () -> Void
    @State private var isHovered = false

    var body: some View {
        HStack(spacing: Space.m) {
            KeyChip(shortcut.trigger, role: .literal)
            Image(systemName: "arrow.right")
                .font(.system(size: 11))
                .foregroundStyle(Palette.Ink.tertiary)
                .accessibilityHidden(true)
            Text(shortcut.expansion.split(whereSeparator: \.isNewline).first.map(String.init) ?? "")
                .textRole(.body)
                .foregroundStyle(Palette.Ink.secondary)
                .lineLimit(1)
                .truncationMode(.tail)
                .frame(maxWidth: .infinity, alignment: .leading)
            HStack(spacing: Space.xs) {
                Button("Edit", action: edit)
                Button("Remove", action: remove)
            }
            .controlSize(.small)
            .opacity(isHovered ? 1 : 0)
            .accessibilityHidden(!isHovered)
        }
        .frame(minHeight: 40)
        .alignmentGuide(.listRowSeparatorLeading) { _ in 0 }
        .contentShape(Rectangle())
        .onHover { isHovered = $0 }
        .animation(isHovered ? Motion.hoverIn : Motion.hoverOut, value: isHovered)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(shortcut.trigger), replaced with \(shortcut.expansion)")
        .accessibilityAction(named: "Edit", edit)
        .accessibilityAction(named: "Remove", remove)
    }
}
