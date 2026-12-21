import SwiftUI

struct ProgressBar: View {
    let fraction: Double

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: Radius.grid, style: .continuous).fill(Palette.Activity.levels[0])
                RoundedRectangle(cornerRadius: Radius.grid, style: .continuous)
                    .fill(Palette.Ink.primary)
                    .frame(width: geometry.size.width * min(max(fraction, 0), 1))
            }
        }
        .frame(height: 4)
        .accessibilityHidden(true)
    }
}
