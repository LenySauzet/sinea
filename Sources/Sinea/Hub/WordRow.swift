import SwiftUI

struct WordRow: View {
    static let usesWidth: CGFloat = 70
    static let addedWidth: CGFloat = 90
    static let actionWidth: CGFloat = 78

    let entry: DictionaryEntry
    let showsAdded: Bool
    let actionTitle: String
    let today: Date
    let action: () -> Void
    @State private var isHovered = false

    var body: some View {
        HStack(spacing: 0) {
            Text(entry.word)
                .textRole(.body)
                .foregroundStyle(Palette.Ink.primary)
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)
            Text(DisplayFormat.count(entry.uses))
                .textRole(.body)
                .monospacedDigit()
                .foregroundStyle(Palette.Ink.secondary)
                .frame(width: Self.usesWidth, alignment: .trailing)
            if showsAdded {
                Text(entry.added.map { DisplayFormat.date($0, today: today) } ?? "")
                    .textRole(.body)
                    .monospacedDigit()
                    .foregroundStyle(Palette.Ink.secondary)
                    .frame(width: Self.addedWidth, alignment: .trailing)
            }
            HStack {
                Spacer(minLength: 0)
                Button(actionTitle, action: action)
                    .controlSize(.small)
                    .opacity(isHovered ? 1 : 0)
                    .accessibilityHidden(!isHovered)
            }
            .frame(width: Self.actionWidth)
        }
        .frame(minHeight: 30)
        .contentShape(Rectangle())
        .onHover { isHovered = $0 }
        .animation(isHovered ? Motion.hoverIn : Motion.hoverOut, value: isHovered)
        .accessibilityElement(children: .combine)
        .accessibilityAction(named: actionTitle, action)
    }
}
