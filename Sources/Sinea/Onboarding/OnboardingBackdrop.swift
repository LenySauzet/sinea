import SwiftUI

struct OnboardingBackdrop: View {
    let isWelcome: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            Palette.Surface.base
            ExposurePlate(mood: .ink)
                .mask {
                    LinearGradient(
                        stops: [
                            .init(color: .white, location: 0), .init(color: .white.opacity(0.85), location: 0.3),
                            .init(color: .clear, location: Metrics.Onboarding.plateFade),
                        ], startPoint: .top, endPoint: .bottom)
                }
                .opacity(isWelcome ? 0 : 1)
            WelcomePlate(isDrifting: isWelcome)
                .opacity(isWelcome ? 1 : 0)
        }
        .animation(reduceMotion ? Motion.reduced : .easeInOut(duration: 0.5), value: isWelcome)
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}
