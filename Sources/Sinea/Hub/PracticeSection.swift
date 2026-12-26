import SineaCore
import SwiftUI

struct PracticeSection: View {
    private static let recentAttempts = 6

    @Bindable var model: HubModel
    let settings: SettingsStore
    let permissions: PermissionCenter
    let practice: PracticeStore
    let actions: HubActions
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let isPracticing = actions.isPracticing()
        let progress = model.practiceProgress
        HubPage(width: .centered) {
            PageHeader("Practice", subtitle: "Learn to trace whole sentences in a single stroke.")
            Banner(
                plate: .practice, headline: "One stroke, *one sentence.*",
                message: "Trace each sentence without lifting your finger. Sinea shows the words it read, so you know what to work on.",
                chips: ["Feedback after every sentence", "Pick up where you left off"]
            )
            sessionCard(isPracticing: isPracticing, progress: progress)
            if practice.log.isEmpty {
                EmptyHero(
                    title: "No sentences yet",
                    caption: "Your accuracy, speed and the words to work on appear here after your first sentence."
                ) {}
                .ribbonFlourish(true)
                .cardSurface()
            } else {
                PracticeFigures(log: practice.log, streak: practice.streak)
                PracticeAttemptList(attempts: practice.log.recent(Self.recentAttempts))
            }
        }
        .task(id: isPracticing) {
            let loaded = await actions.loadPractice()
            var transaction = Transaction()
            transaction.disablesAnimations = model.practiceProgress == nil
            withTransaction(transaction) { model.practiceProgress = loaded }
        }
    }

    private func sessionCard(isPracticing: Bool, progress: PracticeProgress?) -> some View {
        VStack(alignment: .leading, spacing: Space.l) {
            HStack(alignment: .center, spacing: Space.l) {
                sessionContent(isPracticing: isPracticing, progress: progress)
            }
            if (progress?.total ?? 1) > 0 {
                Rectangle().fill(Palette.Line.hairline).frame(height: 0.5)
                corpusProgress(progress ?? .placeholder)
                    .redacted(reason: progress == nil ? .placeholder : [])
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardSurface()
    }

    private func corpusProgress(_ progress: PracticeProgress) -> some View {
        VStack(alignment: .leading, spacing: Space.s) {
            HStack(alignment: .firstTextBaseline) {
                Text(progress.headline)
                    .textRole(.caption)
                    .foregroundStyle(Palette.Ink.secondary)
                    .monospacedDigit()
                Spacer()
                Text(progress.isComplete ? "Every sentence has been traced." : progress.timeLeft)
                    .textRole(.caption)
                    .foregroundStyle(Palette.Ink.tertiary)
            }
            ProgressBar(fraction: progress.fraction)
                .animation(Motion.adaptive(Motion.layout, reduceMotion: reduceMotion), value: progress.fraction)
        }
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private func sessionContent(isPracticing: Bool, progress: PracticeProgress?) -> some View {
        if isPracticing {
            cardText(
                "Practice is open in the keyboard",
                "Trace the sentence in one stroke and see which words Sinea read. Trace again to retry, swipe up with two fingers for the next sentence, down to go back."
            )
            Button("Stop", action: actions.togglePractice).buttonStyle(.pill(.ghost))
        } else if permissions.availability(of: .recordPhrases).isAvailable {
            if progress?.isComplete == true {
                cardText("You’ve traced every sentence", "Go through them again to keep your speed and accuracy up.")
                Button("Practice Again", action: actions.togglePractice).buttonStyle(.pill(.primary))
            } else {
                cardText(
                    practice.log.isEmpty ? "Trace your first sentence" : "Trace the next sentence",
                    "The keyboard shows one sentence at a time. Stop whenever you like: the next session picks up where you left off.")
                Button("Start Practice", action: actions.togglePractice).buttonStyle(.pill(.primary))
            }
        } else if !settings.learnsFromWriting {
            cardText(
                "Practice needs your traces",
                "Practice keeps the sentences you trace. Turn on keeping traces and sent texts in Settings to use it."
            )
            Button("Open Privacy & Data…") { model.showSettings(.privacy) }.buttonStyle(.pill(.ghost))
        } else {
            cardText("Practice sentences are in French for now", "English is on the way.")
            Button("Switch to French…") { model.showSettings(.writing) }.buttonStyle(.pill(.ghost))
        }
    }

    private func cardText(_ title: String, _ detail: String) -> some View {
        VStack(alignment: .leading, spacing: Space.xs) {
            Text(title).textRole(.headline).foregroundStyle(Palette.Ink.primary)
            Text(detail)
                .textRole(.callout)
                .foregroundStyle(Palette.Ink.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
