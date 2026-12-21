import SwiftUI

struct PageShift: ViewModifier {
    let progress: Double
    let reduceMotion: Bool

    func body(content: Content) -> some View {
        content
            .opacity(progress)
            .offset(y: reduceMotion ? 0 : 8 * (1 - progress))
            .blur(radius: reduceMotion ? 0 : 3 * (1 - progress))
    }
}

extension AnyTransition {
    static func page(reduceMotion: Bool) -> AnyTransition {
        .asymmetric(
            insertion: .modifier(
                active: PageShift(progress: 0, reduceMotion: reduceMotion), identity: PageShift(progress: 1, reduceMotion: reduceMotion)
            )
            .animation(reduceMotion ? Motion.reduced : Motion.pageIn.delay(0.06)),
            removal: .opacity.animation(reduceMotion ? Motion.reduced : Motion.pageOut)
        )
    }
}
