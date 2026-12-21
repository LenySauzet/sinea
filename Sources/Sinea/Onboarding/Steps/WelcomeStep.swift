import SwiftUI

struct WelcomeStep: View {
    private static let iconDuration = 0.5
    private static let textDelay = 0.32
    private static let textDuration = 0.36

    let model: OnboardingModel
    let primary: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isShown = false
    @State private var playsArrival = false

    var body: some View {
        VStack(spacing: 0) {
            Spacer()
            Image(nsImage: NSApp.applicationIconImage)
                .resizable()
                .interpolation(.high)
                .frame(width: Metrics.Onboarding.welcomeIcon, height: Metrics.Onboarding.welcomeIcon)
                .shadow(color: .black.opacity(0.35), radius: 18, y: 10)
                .animation(entrance(Self.iconDuration)) { icon in
                    icon.modifier(Materialize(progress: isShown ? 1 : 0, scale: reduceMotion ? 1 : 0.94, blur: reduceMotion ? 0 : 10))
                }
                .accessibilityHidden(true)
            AccentedText(OnboardingStep.welcome.title, role: .hero, color: .white)
                .padding(.top, Space.xl)
                .accessibilityAddTraits(.isHeader)
                .modifier(arrival(0))
            Text(OnboardingStep.welcome.message)
                .textRole(.bodyLarge)
                .foregroundStyle(.white.opacity(0.8))
                .multilineTextAlignment(.center)
                .lineSpacing(3)
                .padding(.top, Space.m)
                .modifier(arrival(1))
            Button(OnboardingStep.welcome.primaryTitle, action: primary)
                .buttonStyle(.pill(.onArt, minWidth: 120))
                .keyboardShortcut(.defaultAction)
                .padding(.top, Space.xxl)
                .modifier(arrival(2))
            Text("About three minutes")
                .textRole(.callout)
                .foregroundStyle(.white.opacity(0.62))
                .padding(.top, Space.m)
                .modifier(arrival(2))
            Spacer()
            StepIndicator(model: model)
                .padding(.bottom, Space.xxl)
        }
        .padding(.top, Metrics.Onboarding.topBarHeight)
        .onAppear {
            playsArrival = !model.hasPlayedWelcome
            model.hasPlayedWelcome = true
            isShown = true
        }
    }

    private func arrival(_ order: Int) -> Arrival {
        Arrival(
            isShown: isShown, distance: reduceMotion ? 0 : 6,
            animation: entrance(Self.textDuration, delay: Self.textDelay + Double(order) * Motion.stagger))
    }

    private func entrance(_ duration: Double, delay: Double = 0) -> Animation? {
        guard playsArrival else { return nil }
        return reduceMotion ? Motion.reduced : .easeOut(duration: duration).delay(delay)
    }
}
