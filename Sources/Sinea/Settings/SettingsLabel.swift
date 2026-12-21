import SwiftUI

struct SettingsLabel: View {
    let title: String
    var detail: String?
    var warning = false
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title)
                .font(.system(size: 13))
                .foregroundStyle(isEnabled ? Palette.Ink.primary : Palette.Ink.tertiary)
            if let detail {
                Text(detail)
                    .font(.system(size: 11.5))
                    .foregroundStyle(warning ? Palette.Signal.warning : Palette.Ink.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
    }
}
