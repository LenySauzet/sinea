import SwiftUI

struct StatusSymbol: View {
    let status: StatusLabel.Status

    var body: some View {
        Group {
            switch status {
            case .success: Image(systemName: Symbol.granted).foregroundStyle(Palette.Signal.success)
            case .warning: Image(systemName: Symbol.missing).foregroundStyle(Palette.Signal.warning)
            case .neutral: Image(systemName: Symbol.notApplicable).foregroundStyle(Palette.Ink.tertiary)
            case .checking: ProgressView().controlSize(.small)
            }
        }
        .frame(width: 16)
        .accessibilityHidden(true)
    }
}
