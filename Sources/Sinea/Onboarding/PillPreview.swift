import SwiftUI

struct PillPreview: View {
    let isShown: Bool

    var body: some View {
        RoundedRectangle(cornerRadius: 4, style: .continuous)
            .fill(Color.white.opacity(0.06))
            .overlay(RoundedRectangle(cornerRadius: 4, style: .continuous).strokeBorder(Color.white.opacity(0.14), lineWidth: 0.5))
            .overlay(alignment: .bottom) {
                Capsule(style: .continuous)
                    .fill(Palette.surface)
                    .overlay(Capsule(style: .continuous).strokeBorder(Color.white.opacity(0.5), lineWidth: 0.5))
                    .frame(width: 12, height: 3)
                    .padding(.bottom, 2.5)
                    .opacity(isShown ? 1 : 0)
            }
            .frame(width: 36, height: 23)
            .accessibilityHidden(true)
    }
}
