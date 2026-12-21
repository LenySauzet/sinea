import SwiftUI

struct CheckRow<Accessory: View>: View {
    let title: String
    let detail: String
    let status: StatusLabel.Status
    @ViewBuilder var accessory: Accessory

    var body: some View {
        HStack(spacing: Space.s) {
            symbol
                .frame(width: 16)
                .accessibilityHidden(true)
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

    @ViewBuilder
    private var symbol: some View {
        switch status {
        case .success: Image(systemName: Symbol.granted).foregroundStyle(Palette.Signal.success)
        case .warning: Image(systemName: Symbol.missing).foregroundStyle(Palette.Signal.warning)
        case .neutral: Image(systemName: Symbol.notApplicable).foregroundStyle(Palette.Ink.tertiary)
        case .checking: ProgressView().controlSize(.mini)
        }
    }
}
