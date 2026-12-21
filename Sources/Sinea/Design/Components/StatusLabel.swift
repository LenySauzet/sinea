import SwiftUI

struct StatusLabel: View {
    enum Status: Equatable {
        case success
        case warning
        case neutral
        case checking
    }

    let title: String
    let status: Status

    init(_ title: String, status: Status) {
        self.title = title
        self.status = status
    }

    var body: some View {
        HStack(spacing: Space.s) {
            symbol
                .frame(width: 16)
                .accessibilityHidden(true)
            Text(title)
                .foregroundStyle(status == .success ? Palette.Ink.primary : Palette.Ink.secondary)
        }
    }

    @ViewBuilder
    private var symbol: some View {
        switch status {
        case .success:
            Image(systemName: Symbol.granted).foregroundStyle(Palette.Signal.success)
        case .warning:
            Image(systemName: Symbol.missing).foregroundStyle(Palette.Signal.warning)
        case .neutral:
            Image(systemName: Symbol.notApplicable).foregroundStyle(Palette.Ink.tertiary)
        case .checking:
            ProgressView().controlSize(.small)
        }
    }
}
