import SineaCore
import SwiftUI

struct FirstSentenceStep: View {
    let model: OnboardingModel
    let settings: SettingsStore
    let permissions: PermissionCenter
    let sandbox: TracingSandbox
    let actions: OnboardingActions
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: Space.l) {
            SandboxWidget(sandbox: sandbox)
                .overlay(alignment: .topTrailing) {
                    Text("Example")
                        .textRole(.caption)
                        .foregroundStyle(.white.opacity(0.7))
                        .padding(.horizontal, 8)
                        .frame(height: 20)
                        .background(Capsule(style: .continuous).fill(.white.opacity(0.1)))
                        .padding(Space.s)
                }
            ExampleBeats(current: sandbox.exampleBeat)
            ZStack {
                if let traced = sandbox.traced {
                    SentenceComparison(traced: traced, result: sandbox.result)
                        .transition(.opacity.combined(with: .offset(y: reduceMotion ? 0 : 6)))
                } else {
                    SentencePrompt(prompt: sandbox.prompt)
                        .transition(.opacity)
                }
            }
            .frame(minHeight: 56)
            .animation(Motion.adaptive(Motion.state, reduceMotion: reduceMotion), value: sandbox.traced)
        }
        .onAppear {
            sandbox.onSend = { model.record($0) }
            sandbox.prepare()
            actions.captureSends(true)
        }
        .onDisappear {
            actions.captureSends(false)
        }
        .task {
            if reduceMotion {
                sandbox.showExample(at: .slide)
            } else {
                await sandbox.playExample()
            }
        }
        .onChange(of: model.firstSentence == nil, initial: true) { _, missing in
            model.isContinueBlocked = missing
        }
    }
}
