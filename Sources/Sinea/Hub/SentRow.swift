import SwiftUI

struct SentRow: View {
    let text: SentText
    let remove: () -> Void

    var body: some View {
        RevealRow {
            HStack(alignment: .firstTextBaseline, spacing: Space.m) {
                Text(text.insertedAt.formatted(date: .omitted, time: .shortened))
                    .textRole(.caption)
                    .foregroundStyle(Palette.Ink.tertiary)
                    .frame(width: Metrics.Home.timeWidth, alignment: .leading)
                Text(text.inserted)
                    .textRole(.body)
                    .foregroundStyle(Palette.Ink.primary)
                    .lineLimit(3)
                    .truncationMode(.tail)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.vertical, 10)
        } actions: {
            CopyButton(text.inserted, name: preview)
            Button(action: remove) {
                Image(systemName: "trash")
            }
            .buttonStyle(.icon())
            .richTooltip("Delete")
            .accessibilityLabel("Delete")
        } values: {
            EmptyView()
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(text.inserted)
        .accessibilityValue(text.insertedAt.formatted(date: .omitted, time: .shortened))
        .accessibilityAction(named: "Copy") { NSPasteboard.general.replaceContents(with: text.inserted) }
        .accessibilityAction(named: "Delete", remove)
    }

    private var preview: String {
        text.inserted.count > 28 ? text.inserted.prefix(26).trimmingCharacters(in: .whitespaces) + "…" : text.inserted
    }
}
