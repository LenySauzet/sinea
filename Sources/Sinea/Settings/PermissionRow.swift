import SwiftUI

struct PermissionRow<Trailing: View>: View {
    let title: String
    let detail: String
    let status: StatusLabel.Status
    @ViewBuilder let trailing: Trailing

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            symbol
                .font(.system(size: 14))
                .frame(width: 16)
                .padding(.top, 1)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                Text(detail)
                    .font(.system(size: 11))
                    .foregroundStyle(Palette.Ink.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: Space.m)
            trailing
        }
    }

    @ViewBuilder
    private var symbol: some View {
        switch status {
        case .success: Image(systemName: Symbol.granted).foregroundStyle(Palette.Signal.success)
        case .warning: Image(systemName: Symbol.missing).foregroundStyle(Palette.Signal.warning)
        case .neutral: Image(systemName: Symbol.notApplicable).foregroundStyle(Palette.Ink.tertiary)
        case .checking: ProgressView().controlSize(.small)
        }
    }
}
