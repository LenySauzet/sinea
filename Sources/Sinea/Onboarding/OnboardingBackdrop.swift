import SwiftUI

struct OnboardingBackdrop: View {
    let step: OnboardingStep
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.appearsActive) private var appearsActive

    var body: some View {
        ZStack {
            TimelineView(.animation(minimumInterval: 1.0 / 30, paused: reduceMotion || !appearsActive)) { context in
                SilkScene(time: reduceMotion ? 0 : context.date.timeIntervalSinceReferenceDate, depth: Double(step.rawValue))
            }
            welcomeScrim
                .opacity(step == .welcome ? 1 : 0)
            stepScrim
                .opacity(step == .welcome ? 0 : 1)
        }
        .animation(reduceMotion ? Motion.reduced : Motion.scene, value: step == .welcome)
        .background(Palette.Silk.void)
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }

    private var welcomeScrim: some View {
        EllipticalGradient(
            stops: [
                .init(color: Palette.Silk.void.opacity(0.55), location: 0), .init(color: Palette.Silk.void.opacity(0), location: 0.56),
            ],
            center: UnitPoint(x: 0.5, y: 0.5), startRadiusFraction: 0, endRadiusFraction: 1)
    }

    private var stepScrim: some View {
        LinearGradient(
            stops: [
                .init(color: Palette.Silk.void.opacity(0.35), location: 0), .init(color: Palette.Silk.void.opacity(0.2), location: 0.3),
                .init(color: Palette.Silk.void.opacity(0.55), location: 0.62), .init(color: Palette.Silk.void.opacity(0.8), location: 0.86),
                .init(color: Palette.Silk.void.opacity(0.6), location: 1),
            ], startPoint: .top, endPoint: .bottom)
    }
}
