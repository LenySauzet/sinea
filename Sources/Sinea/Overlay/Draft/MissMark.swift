import SwiftUI

struct MissMark: View {
    private static let thickness: CGFloat = 1.5

    var body: some View {
        Capsule()
            .fill(Palette.Signal.warning.opacity(0.85))
            .frame(height: Self.thickness)
            .padding(.horizontal, 1)
            .offset(y: 1)
    }
}
