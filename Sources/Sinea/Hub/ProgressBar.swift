import SwiftUI

struct ProgressBar: View {
    let fraction: Double

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                Capsule(style: .continuous).fill(Palette.Activity.levels[0])
                Capsule(style: .continuous)
                    .fill(Palette.Signal.accent)
                    .frame(width: max(geometry.size.width * min(max(fraction, 0), 1), fraction > 0 ? 6 : 0))
            }
        }
        .frame(height: 6)
        .accessibilityHidden(true)
    }
}
