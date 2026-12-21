import SwiftUI

struct PracticeSection: View {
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
            VStack(alignment: .leading, spacing: Space.s) {
                Text(progress?.headline ?? " ")
                    .textRole(.title)
                    .foregroundStyle(Palette.Ink.primary)
                ProgressBar(fraction: progress?.fraction ?? 0)
                    .padding(.vertical, Space.xs)
                Text(progress.map { $0.isComplete ? "Every sentence has at least one recording." : $0.timeLeft } ?? " ")
                    .textRole(.callout)
                    .foregroundStyle(Palette.Ink.secondary)
            }
            .opacity((progress?.total ?? 0) == 0 ? 0 : 1)
            .animation(Motion.adaptive(Motion.state, reduceMotion: reduceMotion), value: progress)
            .accessibilityElement(children: .combine)
            sessionCard(isPracticing: isPracticing)
            VStack(alignment: .leading, spacing: 0) {
                SectionHeader("What it’s for")
                Paragraph(
                    "Practice shows you French sentences one at a time, to trace in one stroke. It builds your speed and accuracy with whole-sentence tracing, and each sentence you trace is saved as a recording that can help train it."
                )
            }
            VStack(alignment: .leading, spacing: 0) {
                SectionHeader("Your recordings")
                Paragraph(
                    "Recordings stay on this Mac. Sinea doesn’t send them anywhere. Export Recordings saves them to a file you choose, so you can share them to help improve whole-sentence tracing. Only the sentences traced in Practice are exported; nothing else leaves this Mac."
                )
            }
        }
        .toolbar {
            ToolbarItem {
                Button("Export Recordings…", action: actions.exportRecordings)
                    .disabled((progress?.recordings ?? 0) == 0)
            }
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

    @ViewBuilder
    private func sessionCard(isPracticing: Bool) -> some View {
        Card {
            VStack(alignment: .leading, spacing: Space.m) {
                if let summary = model.practice.summary, !isPracticing {
                    HStack(spacing: Space.s) {
                        StatusLabel("Last session: \(summary.text)", status: .success)
                            .textRole(.callout)
                        Spacer()
                        Button("Dismiss", systemImage: "xmark") { model.practice.dismiss() }
                            .labelStyle(.iconOnly)
                            .buttonStyle(.borderless)
                            .foregroundStyle(Palette.Ink.tertiary)
                    }
                    Divider()
                }
                sessionContent(isPracticing: isPracticing)
            }
        }
    }

    @ViewBuilder
    private func sessionContent(isPracticing: Bool) -> some View {
        if isPracticing {
            cardText(
                "Practice is open in the keyboard",
                "Trace the sentence shown, then swipe up with two fingers to save it and see the next. Swipe down with two fingers to go back."
            )
            Button("Stop", action: actions.togglePractice)
        } else if permissions.availability(of: .recordPhrases).isAvailable {
            if progress?.isComplete == true {
                cardText(
                    "You’ve traced every sentence",
                    "You can go through them again. Each new pass adds recordings; the ones you made stay.")
                Button("Practice Again", action: actions.togglePractice)
            } else {
                cardText(
                    "Trace the next sentence",
                    "The keyboard opens with one sentence at a time. Stop whenever you like: the next session picks up where you left off.")
                Button("Start Practice", action: actions.togglePractice)
                    .buttonStyle(.borderedProminent)
            }
        } else if !settings.learnsFromWriting {
            cardText(
                "Practice needs your traces",
                "Practice saves the sentences you trace. Turn on keeping traces and sent texts in Settings to use it.")
            Button("Open Privacy & Data…") { SettingsTab.open(.privacy) { openSettings() } }
        } else {
            cardText("Practice sentences are in French for now", "English is on the way.")
            Button("Switch to French…") { SettingsTab.open(.writing) { openSettings() } }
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
    }
}
