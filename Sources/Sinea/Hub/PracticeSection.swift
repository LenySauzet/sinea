import SwiftUI

struct PracticeSection: View {
    static let bannerID = "practice-intro"

    @Bindable var model: HubModel
    let settings: SettingsStore
    let permissions: PermissionCenter
    let actions: HubActions
    @State private var progress: PracticeProgress?
    @Environment(\.openSettings) private var openSettings
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var isPracticing: Bool {
        actions.isPracticing()
    }

    var body: some View {
        let isPracticing = isPracticing
        HubPage {
            PageHeader("Practice", subtitle: "Real sentences to trace, one stroke each.") {
                Button("Export Recordings…", action: actions.exportRecordings)
                    .buttonStyle(.pill(.ghost, size: .small))
                    .disabled((progress?.recordings ?? 0) == 0)
            }
            .pageEntrance(0)
            if !model.isDismissed(Self.bannerID) {
                Banner(
                    mood: HubSection.practice.mood, headline: "Trace whole *sentences.*",
                    message:
                        "French sentences, one at a time, each in a single stroke. It builds speed, and each one you trace can help train Sinea.",
                    chips: ["One stroke per sentence", "Pick up where you left off"]
                ) {
                    model.dismiss(Self.bannerID)
                }
                .pageEntrance(1)
            }
            sessionCard(isPracticing: isPracticing).pageEntrance(2)
            recordingsNote.pageEntrance(3)
        }
        .task(id: isPracticing) {
            let loaded = await actions.loadPractice()
            var transaction = Transaction()
            transaction.disablesAnimations = progress == nil
            withTransaction(transaction) { progress = loaded }
            if isPracticing {
                if model.practice.startedAt == nil { model.practice.start(done: loaded.recordings) }
            } else {
                model.practice.finish(done: loaded.recordings)
            }
        }
    }

    private func sessionCard(isPracticing: Bool) -> some View {
        VStack(alignment: .leading, spacing: Space.l) {
            if let summary = model.practice.summary, !isPracticing {
                HStack(spacing: Space.s) {
                    StatusLabel("Last session: \(summary.text)", status: .success)
                        .textRole(.callout)
                    Spacer()
                    Button {
                        withAnimation(Motion.adaptive(Motion.dismiss, reduceMotion: reduceMotion)) { model.practice.dismiss() }
                    } label: {
                        Image(systemName: "xmark")
                    }
                    .buttonStyle(.icon())
                    .richTooltip("Dismiss")
                    .accessibilityLabel("Dismiss")
                }
                Rectangle().fill(Palette.Line.hairline).frame(height: 0.5)
            }
            HStack(alignment: .center, spacing: Space.l) {
                sessionContent(isPracticing: isPracticing)
            }
            if let progress, progress.total > 0 {
                VStack(alignment: .leading, spacing: Space.s) {
                    HStack(alignment: .firstTextBaseline) {
                        HStack(spacing: 0) {
                            Text(progress.done, format: .number.locale(DisplayFormat.numbers))
                                .slidingNumber(Double(progress.done))
                            Text(" of \(DisplayFormat.count(progress.total)) sentences traced")
                        }
                        .font(.system(size: 12.5, weight: .medium))
                        .foregroundStyle(Palette.Ink.primary)
                        Spacer()
                        Text(progress.isComplete ? "Every sentence has a recording." : progress.timeLeft)
                            .textRole(.caption)
                            .foregroundStyle(Palette.Ink.tertiary)
                    }
                    ProgressBar(fraction: progress.fraction)
                        .animation(Motion.adaptive(Motion.count, reduceMotion: reduceMotion), value: progress.fraction)
                }
                .accessibilityElement(children: .combine)
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardSurface()
    }

    @ViewBuilder
    private func sessionContent(isPracticing: Bool) -> some View {
        if isPracticing {
            cardText(
                "Practice is open in the keyboard",
                "Trace the sentence shown, then swipe up with two fingers to save it and see the next. Swipe down with two fingers to go back."
            )
            Button("Stop", action: actions.togglePractice).buttonStyle(.pill(.ghost))
        } else if permissions.availability(of: .recordPhrases).isAvailable {
            if progress?.isComplete == true {
                cardText(
                    "You’ve traced every sentence", "You can go through them again. Each new pass adds recordings; the ones you made stay.")
                Button("Practice Again", action: actions.togglePractice).buttonStyle(.pill(.primary))
            } else {
                cardText(
                    "Trace the next sentence",
                    "The keyboard opens with one sentence at a time. Stop whenever you like: the next session picks up where you left off.")
                Button("Start Practice", action: actions.togglePractice).buttonStyle(.pill(.primary))
            }
        } else if !settings.learnsFromWriting {
            cardText(
                "Practice needs your traces",
                "Practice saves the sentences you trace. Turn on keeping traces and sent texts in Settings to use it."
            )
            Button("Open Privacy & Data…") { SettingsTab.open(.privacy) { openSettings() } }.buttonStyle(.pill(.ghost))
        } else {
            cardText("Practice sentences are in French for now", "English is on the way.")
            Button("Switch to French…") { SettingsTab.open(.writing) { openSettings() } }.buttonStyle(.pill(.ghost))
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

    private var recordingsNote: some View {
        HStack(alignment: .top, spacing: Space.m) {
            Image(systemName: "lock.fill")
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(Palette.Ink.secondary)
                .frame(width: 28, height: 28)
                .background(Circle().fill(Palette.Surface.raised))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text("Your recordings stay on this Mac").textRole(.headline).foregroundStyle(Palette.Ink.primary)
                Text(
                    "Sinea doesn’t send them anywhere. Export Recordings saves the sentences traced in Practice to a file you choose, so you can share them to help improve whole-sentence tracing. Nothing else leaves this Mac."
                )
                .textRole(.callout)
                .foregroundStyle(Palette.Ink.secondary)
                .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.horizontal, 4)
        .accessibilityElement(children: .combine)
    }
}
