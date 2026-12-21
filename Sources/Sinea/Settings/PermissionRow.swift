import SwiftUI

struct PermissionRow<Trailing: View>: View {
    let title: String
    let detail: String
    let status: StatusLabel.Status
    @ViewBuilder let trailing: Trailing

    var body: some View {
        SettingsRow {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                StatusSymbol(status: status).font(.system(size: 13))
                SettingsLabel(title: title, detail: detail)
            }
        } trailing: {
            trailing
                .font(.system(size: 12))
                .foregroundStyle(Palette.Ink.secondary)
        }
    }
}
