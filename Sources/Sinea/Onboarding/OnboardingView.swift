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
            OnboardingBackdrop(step: model.step)
            page
                .id(model.step)
                .transition(.page(forward: model.isMovingForward, reduceMotion: reduceMotion))
            VStack(spacing: 0) {
                StepIndicator(model: model)
                    .frame(height: Metrics.Onboarding.topBarHeight)
                Spacer(minLength: 0)
                if model.step != .welcome {
                    footer
                        .transition(.page(forward: true, reduceMotion: reduceMotion))
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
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

    @ViewBuilder
    private var page: some View {
        if model.step == .welcome {
            WelcomeStep(model: model, primary: primary)
        } else {
            VStack(spacing: 0) {
                VStack(spacing: Space.m) {
                    AccentedText(title, role: .step, color: .white)
                        .multilineTextAlignment(.center)
                        .accessibilityAddTraits(.isHeader)
                    Text(message)
                        .textRole(.bodyLarge)
                        .foregroundStyle(.white.opacity(0.75))
                        .multilineTextAlignment(.center)
                        .lineSpacing(2)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.top, Metrics.Onboarding.topBarHeight + Metrics.Onboarding.titleInset)
                stage
                    .frame(width: Metrics.Onboarding.contentWidth)
                    .padding(.top, Space.xl)
                Spacer(minLength: 0)
            }
            .padding(.bottom, Metrics.Onboarding.footerHeight)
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
                    .buttonStyle(.pill(.quiet))
            }
            Spacer()
            if let quiet = quietAction {
                Button(quiet.title, action: quiet.perform)
                    .buttonStyle(.pill(.quiet))
            }
            Button(model.step.primaryTitle, action: primary)
                .buttonStyle(.pill(model.isContinueBlocked ? .ghost : .onArt, minWidth: model.step == .done ? 120 : 96))
                .keyboardShortcut(.defaultAction)
                .disabled(model.isContinueBlocked)
                .animation(
                    Motion.adaptive(.spring(duration: 0.35, bounce: 0.2), reduceMotion: reduceMotion), value: model.isContinueBlocked)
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
