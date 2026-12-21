import SwiftUI

struct DeltaChip: View {
    let text: String

    var body: some View {
        HStack(spacing: 3) {
            Image(systemName: "arrow.up.right").font(.system(size: 9, weight: .bold))
            Text(text).font(.system(size: 11.5, weight: .semibold)).monospacedDigit()
        }
        .foregroundStyle(Palette.Signal.success)
        .padding(.horizontal, 7)
        .frame(height: 20)
        .background(Capsule(style: .continuous).fill(Palette.Signal.success.opacity(0.12)))
    }
}
