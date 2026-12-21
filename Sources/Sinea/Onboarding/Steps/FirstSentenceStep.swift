import SineaCore
import SwiftUI

struct FirstSentenceStep: View {
    let model: OnboardingModel
    let settings: SettingsStore
    let permissions: PermissionCenter
    let sandbox: TracingSandbox
    let trackpad: TrackpadCheck
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var offersOneStroke: Bool {
        sandbox.result != nil && permissions.availability(of: .wholeSentence).isAvailable && settings.tracesPhrases
    }

    var body: some View {
        VStack(spacing: Space.m) {
            SandboxWidget(sandbox: sandbox)
            ZStack {
                if let traced = sandbox.traced {
                    SentenceComparison(traced: traced, result: sandbox.result)
                        .transition(.opacity.combined(with: .offset(y: reduceMotion ? 0 : 6)))
                } else {
                    SentencePrompt(prompt: sandbox.prompt, typing: sandbox.typing)
                        .transition(.opacity)
                }
            }
            .frame(minHeight: 56)
            .animation(Motion.adaptive(Motion.state, reduceMotion: reduceMotion), value: sandbox.traced)
            if offersOneStroke {
                Text("Now try it in one stroke, without lifting between words.")
                    .textRole(.callout)
                    .foregroundStyle(Palette.Ink.secondary)
            }
        }
        .onAppear {
            sandbox.onSend = { model.record($0) }
            sandbox.activate()
            trackpad.forward = { [sandbox] frame in sandbox.receive(frame) }
        }
        .onDisappear {
            trackpad.forward = nil
            sandbox.deactivate()
        }
        .task {
            guard !reduceMotion else { return }
            await sandbox.playGhost()
        }
        .onChange(of: model.firstSentence == nil, initial: true) { _, missing in
            model.isContinueBlocked = missing
        }
    }
}
