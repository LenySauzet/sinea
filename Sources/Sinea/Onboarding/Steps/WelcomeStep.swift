import SwiftUI

struct WelcomeStep: View {
    let model: OnboardingModel
    let primary: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Spacer()
            Image(nsImage: NSApp.applicationIconImage)
                .resizable()
                .interpolation(.high)
                .frame(width: 128, height: 128)
                .accessibilityHidden(true)
            Text(OnboardingStep.welcome.title)
                .textRole(.welcome)
                .foregroundStyle(Palette.Ink.primary)
                .padding(.top, Space.l)
                .accessibilityAddTraits(.isHeader)
            Text(OnboardingStep.welcome.message)
                .textRole(.bodyLarge)
                .foregroundStyle(Palette.Ink.secondary)
                .multilineTextAlignment(.center)
                .padding(.top, Space.s)
            Button(OnboardingStep.welcome.primaryTitle, action: primary)
                .buttonStyle(CapsuleButtonStyle(kind: .primary, minWidth: 120))
                .keyboardShortcut(.defaultAction)
                .padding(.top, Space.xxl)
            Text("About three minutes")
                .textRole(.caption)
                .foregroundStyle(Palette.Ink.tertiary)
                .padding(.top, Space.m)
            Spacer()
            StepIndicator(model: model)
                .padding(.bottom, Space.xl)
        }
    }
}
