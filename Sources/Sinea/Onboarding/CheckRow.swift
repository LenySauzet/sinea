import SwiftUI

struct CheckRow<Accessory: View>: View {
    let title: String
    let detail: String
    let status: StatusLabel.Status
    @ViewBuilder var accessory: Accessory

    var body: some View {
        HStack(spacing: Space.s) {
            StatusSymbol(status: status)
            Text(title)
                .textRole(.body)
                .foregroundStyle(Palette.Ink.primary)
            Spacer(minLength: Space.m)
            Text(detail)
                .textRole(.callout)
                .foregroundStyle(Palette.Ink.secondary)
                .lineLimit(1)
            accessory
        }
        .frame(minHeight: 30)
        .padding(.horizontal, Space.l)
        .accessibilityElement(children: .combine)
    }
}
