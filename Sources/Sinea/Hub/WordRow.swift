import AppKit
import SwiftUI

struct WordRow: View {
    static let usesWidth: CGFloat = 60
    static let addedWidth: CGFloat = 96

    let entry: DictionaryEntry
    let showsAdded: Bool
    let actionTitle: String
    let today: Date
    var isSelected = false
    var isFocused = false
    let copy: () -> Void
    let action: () -> Void

    var body: some View {
        RevealRow(isSelected: isSelected, isFocused: isFocused) {
            Text(entry.word)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(Palette.Ink.primary)
                .lineLimit(1)
        } actions: {
            CopyButton(entry.word)
            Button(actionTitle, action: action)
                .buttonStyle(.pill(.ghost, size: .small))
        } values: {
            Text(entry.uses, format: .number.locale(DisplayFormat.numbers))
                .font(.system(size: 12.5))
                .monospacedDigit()
                .foregroundStyle(Palette.Ink.secondary)
                .frame(width: Self.usesWidth, alignment: .trailing)
            if showsAdded {
                Text(entry.added.map { DisplayFormat.date($0, today: today) } ?? "")
                    .font(.system(size: 12.5))
                    .monospacedDigit()
                    .foregroundStyle(Palette.Ink.tertiary)
                    .frame(width: Self.addedWidth, alignment: .trailing)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(entry.word)
        .accessibilityValue(spokenValue)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityAction(named: "Copy", copy)
        .accessibilityAction(named: actionTitle, action)
    }

    private var spokenValue: String {
        let uses = DisplayFormat.counted(entry.uses, "use", "uses")
        guard showsAdded, let added = entry.added else { return uses }
        return "\(uses), added \(DisplayFormat.date(added, today: today))"
    }
}
