import SwiftUI

struct OnboardingView: View {
    @Bindable var model: OnboardingModel
    let settings: SettingsStore
    let hotKey: HotKey
    let permissions: PermissionCenter
    let trackpad: TrackpadCheck
    let sandbox: TracingSandbox
    let actions: OnboardingActions
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.appearsActive) private var appearsActive

    var body: some View {
        ZStack(alignment: .top) {
            if model.step == .welcome {
                WelcomeStep(model: model, primary: primary)
                    .transition(.opacity)
            } else {
                frame
            }
        }
        .frame(width: Metrics.Onboarding.size.width, height: Metrics.Onboarding.size.height)
        .background(Palette.Surface.canvas)
        .ignoresSafeArea()
        .environment(\.colorScheme, .dark)
        .tint(Palette.Signal.accent)
        .animation(Motion.adaptive(Motion.page, reduceMotion: reduceMotion), value: model.step)
        .onChange(of: model.step.readsContacts && appearsActive, initial: true) { _, reads in
            actions.readContacts(reads)
        }
        .sheet(isPresented: $model.isConfirmingSetUpLater) {
            SetUpLaterSheet(model: model)
        }
    }

    private var frame: some View {
        VStack(spacing: 0) {
            StepIndicator(model: model)
                .frame(height: Metrics.Onboarding.topBarHeight)
            VStack(spacing: 0) {
                VStack(spacing: Space.s) {
                    Text(title)
                        .textRole(.display)
                        .foregroundStyle(Palette.Ink.primary)
                        .accessibilityAddTraits(.isHeader)
                    Text(message)
                        .textRole(.bodyLarge)
                        .foregroundStyle(Palette.Ink.secondary)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.top, Metrics.Onboarding.titleInset)
                stage
                    .frame(width: Metrics.Onboarding.contentWidth)
                    .padding(.top, Space.xl)
                Spacer(minLength: 0)
            }
            .id(model.step)
            .transition(.page(reduceMotion: reduceMotion))
            footer
        }
    }

    private var title: String {
        model.step == .done && model.isReduced ? OnboardingStep.reducedTitle : model.step.title
    }

    private var message: String {
        model.step == .done
            ? OnboardingStep.readyMessage(shortcut: settings.shortcut, opensWithSwipe: settings.opensWithSwipe)
            : model.step.message
    }

    @ViewBuilder
    private var stage: some View {
        switch model.step {
        case .welcome: EmptyView()
        case .permissions: PermissionsStep(model: model, settings: settings, permissions: permissions, trackpad: trackpad)
        case .trackpad: TrackpadStep(model: model, settings: settings, permissions: permissions, check: trackpad)
        case .firstSentence:
            FirstSentenceStep(model: model, settings: settings, permissions: permissions, sandbox: sandbox, trackpad: trackpad)
        case .summon:
            SummonStep(
                model: model, settings: settings, hotKey: hotKey, permissions: permissions, isKeyboardOpen: actions.isKeyboardOpen)
        case .done: DoneStep(model: model, settings: settings, openHub: openHub)
        }
    }

    private var footer: some View {
        HStack(spacing: Space.m) {
            if model.step != .done {
                Button("Back", action: model.back)
                    .buttonStyle(.quiet)
            }
            Spacer()
            if let quiet = quietAction {
                Button(quiet.title, action: quiet.perform)
                    .buttonStyle(.quiet)
            }
            Button(model.step.primaryTitle, action: primary)
                .buttonStyle(CapsuleButtonStyle(kind: .primary, minWidth: model.step == .done ? 120 : 0))
                .keyboardShortcut(.defaultAction)
                .disabled(model.isContinueBlocked)
        }
        .padding(.horizontal, Metrics.Onboarding.footerInset.width)
        .padding(.bottom, Metrics.Onboarding.footerInset.height)
    }

    private var quietAction: (title: String, perform: () -> Void)? {
        switch model.step {
        case .permissions where !permissions.status(of: .pasting).isGranted:
            ("Set Up Later", { model.isConfirmingSetUpLater = true })
        case .trackpad:
            ("Skip", model.skipRemaining)
        case .firstSentence where sandbox.traced != nil:
            ("Try Again", sandbox.tryAgain)
        case .firstSentence where model.firstSentence == nil:
            ("Skip", model.skipRemaining)
        default:
            nil
        }
    }

    private func openHub(_ section: HubSection) {
        model.advance()
        actions.openHub(section)
    }

    private func primary() {
        let finishes = model.step == .done
        model.advance()
        if finishes { actions.startWriting() }
    }
}
