import SwiftUI

struct WelcomePlate: View {
    let isDrifting: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.appearsActive) private var appearsActive

    var body: some View {
        GeometryReader { proxy in
            TimelineView(.animation(minimumInterval: 1.0 / 30, paused: reduceMotion || !appearsActive || !isDrifting)) { context in
                let phase = 2 * Double.pi * context.date.timeIntervalSinceReferenceDate / Metrics.Onboarding.driftPeriod
                ExposurePlate(mood: .dusk, ribbons: Metrics.Onboarding.welcomeRibbons)
                    .scaleEffect(1.05)
                    .offset(
                        x: reduceMotion ? 0 : proxy.size.width * 0.02 * sin(phase),
                        y: reduceMotion ? 0 : proxy.size.height * 0.012 * cos(phase * 0.8))
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .clipped()
    }
}
