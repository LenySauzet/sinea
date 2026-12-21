import SwiftUI

struct TooltipBubble: View {
    static let height: CGFloat = 26

    let text: String
    var keys: [String] = []

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Radius.tooltip, style: .continuous)
        HStack(spacing: 6) {
            Text(text)
                .textRole(.tooltip)
                .foregroundStyle(Palette.Tooltip.ink)
            ForEach(Array(keys.enumerated()), id: \.offset) { _, key in
                Text(key)
                    .font(.system(size: 10.5, weight: .medium))
                    .foregroundStyle(Palette.Tooltip.secondaryInk)
                    .padding(.horizontal, 4)
                    .frame(minWidth: 16, minHeight: 16)
                    .background(RoundedRectangle(cornerRadius: Radius.tag, style: .continuous).fill(Palette.Tooltip.keyFill))
            }
        }
        .lineLimit(1)
        .padding(.horizontal, 9)
        .frame(height: Self.height)
        .background(shape.fill(Palette.Tooltip.fill))
        .overlay(shape.strokeBorder(Palette.Tooltip.border, lineWidth: 0.5))
        .elevation(.tooltip)
        .environment(\.colorScheme, .dark)
    }
}
