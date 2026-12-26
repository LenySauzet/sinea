import SwiftUI

struct RowReveal: Transition {
    func body(content: Content, phase: TransitionPhase) -> some View {
        content.clipShape(RevealedTop(fraction: phase.isIdentity ? 1 : 0))
    }
}

private nonisolated struct RevealedTop: Shape {
    var fraction: Double

    var animatableData: Double {
        get { fraction }
        set { fraction = newValue }
    }

    func path(in rect: CGRect) -> Path {
        Path(CGRect(x: rect.minX, y: rect.minY, width: rect.width, height: rect.height * fraction))
    }
}
