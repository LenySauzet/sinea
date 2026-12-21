import SwiftUI

struct Materialize: ViewModifier {
    let progress: Double
    var scale: Double = 0.94
    var blur: Double = 10
    var anchor: UnitPoint = .center

    func body(content: Content) -> some View {
        content
            .scaleEffect(scale + (1 - scale) * progress, anchor: anchor)
            .blur(radius: blur * (1 - progress))
            .opacity(progress)
    }
}
