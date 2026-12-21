import SwiftUI

struct SettingRow<Control: View>: View {
    let title: String
    var detail: String?
    var detailIsWarning = false
    @ViewBuilder var control: Control

    var body: some View {
        HStack(spacing: Space.m) {
            VStack(alignment: .leading, spacing: Space.xxs) {
                Text(title).textRole(.body).foregroundStyle(Palette.Ink.primary)
                if let detail {
                    Text(detail)
                        .textRole(.caption)
                        .foregroundStyle(detailIsWarning ? Palette.Signal.warning : Palette.Ink.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Spacer(minLength: Space.m)
            control
        }
        .padding(.horizontal, Space.l)
        .padding(.vertical, Space.s)
        .frame(minHeight: 40)
    }
}
