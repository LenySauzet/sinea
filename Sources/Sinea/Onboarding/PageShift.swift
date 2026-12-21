import SwiftUI

struct PageShift: ViewModifier {
    let progress: Double
    let scale: CGFloat

    func body(content: Content) -> some View {
        content
            .scaleEffect(1 + (scale - 1) * (1 - progress))
            .blur(radius: Metrics.Onboarding.pageBlur * (1 - progress))
            .opacity(progress)
    }
}

extension AnyTransition {
    static func page(forward: Bool, reduceMotion: Bool) -> AnyTransition {
        guard !reduceMotion else { return .opacity.animation(Motion.reduced) }
        let step = Metrics.Onboarding.pageScale
        return .asymmetric(
            insertion: .modifier(
                active: PageShift(progress: 0, scale: forward ? 1 + step : 1 - step), identity: PageShift(progress: 1, scale: 1)
            )
            .animation(Motion.pageEnter),
            removal: .modifier(active: PageShift(progress: 0, scale: 1 - step), identity: PageShift(progress: 1, scale: 1))
                .animation(Motion.pageExit)
        )
    }
}
