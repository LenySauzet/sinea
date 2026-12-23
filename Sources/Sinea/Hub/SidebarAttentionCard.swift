import SwiftUI

struct SidebarAttentionCard: View {
    let status: AppMenu.Status

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Radius.group, style: .continuous)
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline, spacing: 7) {
                Image(systemName: Symbol.attention)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(Palette.Signal.warning)
                    .symbolEffect(.pulse, options: .nonRepeating, value: status.message)
                    .accessibilityHidden(true)
                Text(status.message)
                    .font(.system(size: 12.5, weight: .semibold))
                    .foregroundStyle(Palette.Ink.primary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Button(status.fixTitle, action: status.fix)
                .buttonStyle(.pill(.primary, size: .small, minWidth: Metrics.Hub.sidebarRowWidth - 24))
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(shape.fill(Palette.Signal.warning.opacity(0.09)))
        .overlay(shape.strokeBorder(Palette.Signal.warning.opacity(0.3), lineWidth: 0.5))
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Needs attention")
    }
}
