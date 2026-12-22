import SwiftUI

struct TrackpadStep: View {
    let model: OnboardingModel
    @Bindable var settings: SettingsStore
    let permissions: PermissionCenter
    let check: TrackpadCheck
    let isKeyboardOpen: () -> Bool
    @Environment(\.appearsActive) private var appearsActive
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var hasClosed = false

    private var verdict: TrackpadVerdict {
        TrackpadVerdict(
            contacts: permissions.status(of: .trackpadContacts), opensWithSwipe: settings.opensWithSwipe, conflict: check.conflict,
            hasSwiped: check.hasSwiped)
    }

    var body: some View {
        VStack(spacing: Space.l) {
            Well {
                if verdict == .noTrackpad || verdict == .unavailable {
                    Image(systemName: "rectangle.slash")
                        .font(.system(size: 34, weight: .light))
                        .foregroundStyle(Palette.Ink.onWellSecondary)
                } else {
                    TouchStage()
                        .padding(.vertical, Space.l)
                }
            }
            .frame(height: Metrics.Onboarding.stageSize.height)
            result
                .frame(maxWidth: .infinity, alignment: .leading)
                .animation(Motion.adaptive(Motion.grant, reduceMotion: reduceMotion), value: verdict)
        }
        .onChange(of: verdict.allowsContinue(hasSwiped: check.hasSwiped, hasAddressedConflict: check.hasAddressedConflict), initial: true) {
            model.isContinueBlocked = !$1
        }
        .onChange(of: verdict) { previous, verdict in
            if verdict == .works, previous != .works { Haptics { settings.playsHaptics }.play(.structure) }
        }
        .onChange(of: isKeyboardOpen()) { wasOpen, isOpen in
            if wasOpen, !isOpen, check.hasSwiped, !hasClosed {
                hasClosed = true
                Haptics { settings.playsHaptics }.play(.structure)
            }
        }
        .onChange(of: appearsActive) { if $1 { check.checkSystemGestures() } }
        .onAppear(perform: check.checkSystemGestures)
    }

    private var shortcutPhrase: String {
        settings.shortcut?.title ?? "a shortcut, chosen in the next step,"
    }

    @ViewBuilder
    private var result: some View {
        switch verdict {
        case .waiting:
            StatusLabel("Waiting for a three-finger swipe down…", status: .checking)
                .textRole(.callout)
        case .works:
            StatusLabel(
                hasClosed ? "Perfect. You can open and close Sinea anytime." : "It works. Now swipe down with two fingers to close it.",
                status: .success
            )
            .textRole(.callout)
            .contentTransition(.opacity)
            .symbolEffect(.bounce, options: .nonRepeating, value: reduceMotion ? false : hasClosed)
        case .shortcutOnly:
            if let shortcut = settings.shortcut {
                StatusLabel(
                    "Sinea opens with \(shortcut.title). You can turn the gesture back on in Settings › Trackpad.", status: .success
                )
                .textRole(.callout)
            } else {
                StatusLabel(
                    "The gesture is off. Choose a shortcut in the next step, or turn it back on in Settings › Trackpad.", status: .neutral
                )
                .textRole(.callout)
            }
        case .noTrackpad:
            StatusLabel(
                "Sinea needs a Force Touch trackpad for gestures. You can still open it with \(shortcutPhrase) and click keys.",
                status: .neutral
            )
            .textRole(.callout)
        case .unavailable:
            StatusLabel(
                "This version of macOS doesn’t share trackpad contacts with Sinea. Open it with \(shortcutPhrase) and click keys.",
                status: .warning
            )
            .textRole(.callout)
        case .conflict(let conflict):
            VStack(alignment: .leading, spacing: Space.m) {
                StatusLabel(conflict.explanation, status: .warning)
                    .textRole(.callout)
                    .fixedSize(horizontal: false, vertical: true)
                HStack(spacing: Space.s) {
                    Button(conflict.settingsTitle) {
                        check.hasAddressedConflict = true
                        permissions.open(conflict.pane)
                    }
                    .buttonStyle(.pill(.ghost))
                    Button(settings.shortcut.map { "Use \($0.title) Instead" } ?? "Use a Shortcut Instead") {
                        check.hasAddressedConflict = true
                        settings.opensWithSwipe = false
                    }
                    .buttonStyle(.pill(.ghost))
                    Spacer(minLength: 0)
                    Button("Check Again", action: check.checkSystemGestures)
                        .buttonStyle(.pill(.quiet))
                }
                .lineLimit(1)
                .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}
