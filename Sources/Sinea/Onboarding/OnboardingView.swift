import SwiftUI

struct OnboardingView: View {
    @Bindable var model: OnboardingModel
    let settings: SettingsStore
    let permissions: PermissionCenter
    let actions: OnboardingActions
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Group {
            if model.step == .welcome {
                WelcomeStep(model: model, primary: primary)
            } else {
                frame
            }
        }
        .frame(width: Metrics.Onboarding.size.width, height: Metrics.Onboarding.size.height)
        .background(Palette.Surface.canvas)
        .environment(\.colorScheme, .dark)
        .animation(Motion.adaptive(Motion.page, reduceMotion: reduceMotion), value: model.step)
    }

    private var frame: some View {
        VStack(spacing: 0) {
            StepIndicator(model: model)
                .frame(height: Metrics.Onboarding.topBarHeight)
            VStack(spacing: Space.s) {
                Text(model.step.title)
                    .textRole(.display)
                    .foregroundStyle(Palette.Ink.primary)
                    .accessibilityAddTraits(.isHeader)
                Text(model.step.message)
                    .textRole(.bodyLarge)
                    .foregroundStyle(Palette.Ink.secondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.top, 20)
            stage
                .frame(width: Metrics.Onboarding.contentWidth)
                .padding(.top, Space.xl)
            Spacer(minLength: 0)
            footer
        }
        .id(model.step)
        .transition(.opacity)
    }

    @ViewBuilder
    private var stage: some View {
        switch model.step {
        case .welcome: EmptyView()
        case .permissions: PermissionsStep(model: model, permissions: permissions)
        case .trackpad: TrackpadStep(model: model, settings: settings, permissions: permissions)
        case .firstSentence: FirstSentenceStep(model: model, settings: settings)
        case .summon: SummonStep(settings: settings, permissions: permissions)
        case .done: DoneStep(model: model, settings: settings, openHub: actions.openHub)
        }
    }

    private var footer: some View {
        HStack(spacing: Space.m) {
            Button("Back", action: model.back)
                .buttonStyle(.quiet)
            Spacer()
            if let quiet = model.step.quietTitle {
                Button(quiet, action: model.performQuietAction)
                    .buttonStyle(.quiet)
            }
            Button(model.step.primaryTitle, action: primary)
                .buttonStyle(.primaryCapsule)
                .keyboardShortcut(.defaultAction)
                .disabled(model.isContinueBlocked)
        }
        .padding(.horizontal, Metrics.Onboarding.footerInset.width)
        .padding(.bottom, Metrics.Onboarding.footerInset.height)
    }

    private func primary() {
        if model.step == .done {
            model.advance()
            actions.startWriting()
        } else {
            model.advance()
        }
    }
}
