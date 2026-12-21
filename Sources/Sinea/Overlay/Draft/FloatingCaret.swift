import SwiftUI

struct FloatingCaret: View {
    let height: CGFloat

    @State private var isLifted = false

    var body: some View {
        Capsule()
            .fill(Palette.caret)
            .frame(width: Caret.width, height: height)
            .shadow(color: .black.opacity(0.55), radius: 5, y: 3)
            .shadow(color: Palette.trailMiddle.opacity(0.35), radius: 10)
            .scaleEffect(isLifted ? 1 : 0.72)
            .frame(width: 0, height: 0)
            .onAppear { withAnimation(Motion.quick) { isLifted = true } }
    }
}
