import SwiftUI

struct SentenceComparison: View {
    let traced: String
    let result: FirstSentence?

    var body: some View {
        HStack(spacing: 0) {
            column(title: "You traced") {
                Text(traced).textRole(.body).foregroundStyle(Palette.Ink.secondary)
            }
            Image(systemName: "arrow.right")
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(Palette.Ink.tertiary)
                .frame(width: 40)
                .accessibilityHidden(true)
            column(title: result.map { $0.isCleaned ? "Sinea sent" : "Sinea sent (no cleanup)" } ?? "Sinea sent") {
                if let result {
                    Text(result.sent).textRole(.body).foregroundStyle(Palette.Ink.primary)
                } else {
                    HStack(spacing: Space.s) {
                        ProgressView().controlSize(.mini)
                        Text("Cleaning up…").textRole(.body).foregroundStyle(Palette.Ink.tertiary)
                    }
                }
            }
        }
        .padding(.horizontal, Space.l)
        .padding(.vertical, Space.m)
        .frame(minHeight: 56)
        .background(RoundedRectangle(cornerRadius: Radius.card, style: .continuous).fill(Palette.Surface.card))
        .accessibilityElement(children: .combine)
    }

    private func column(title: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: Space.xs) {
            Text(title).textRole(.caption).foregroundStyle(Palette.Ink.tertiary)
            content().lineLimit(2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
