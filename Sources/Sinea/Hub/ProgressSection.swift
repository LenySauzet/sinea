import SineaCore
import SwiftUI

struct ProgressSection: View {
    @Bindable var model: HubModel
    let activity: ActivityStore
    let openKeyboard: () -> Void
    let seeGestures: () -> Void
    var today: Day?
    @State private var hasSettled = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var currentDay: Day {
        today ?? activity.day(of: .now)
    }

    var body: some View {
        let summary = ProgressSummary(log: activity.log, range: model.progressRange, today: currentDay)
        HubPage {
            PageHeader("Progress") {
                if summary.hasHistory { rangeMenu }
            }
            .pageEntrance(0)
            if summary.hasHistory {
                if let milestone = activity.log.milestones.first, !model.isDismissed(milestone.bannerID) {
                    Banner(mood: HubSection.progress.mood, headline: milestone.headline, message: milestone.message) {
                        model.dismiss(milestone.bannerID)
                    }
                    .pageEntrance(1)
                }
                figures(summary)
                    .zIndex(1)
                    .pageEntrance(2)
            } else {
                Banner(
                    mood: HubSection.progress.mood, headline: "Your progress *starts here.*",
                    message:
                        "Write a few sentences. After about \(ProgressSummary.minimumTracedWords) traced words you’ll see how often Sinea gets them right on the first try.",
                    action: Banner.Action(title: "Open Keyboard", perform: openKeyboard)
                )
                .pageEntrance(1)
            }
            activityCard.pageEntrance(3)
            let milestones = activity.log.milestones
            if !milestones.isEmpty {
                MilestoneList(milestones: milestones, today: currentDay).pageEntrance(3)
            }
            if !summary.hasHistory {
                HStack(spacing: Space.s) {
                    Text("New to tracing?").textRole(.callout).foregroundStyle(Palette.Ink.secondary)
                    Button("See Gestures", action: seeGestures).buttonStyle(.pill(.ghost, size: .small))
                }
                .pageEntrance(3)
            }
        }
        .task(id: summary.figures.map(\.value)) { await settle(summary.figures) }
    }

    private func figures(_ summary: ProgressSummary) -> some View {
        HStack(spacing: 12) {
            ForEach(summary.figures) { figure in
                let shown = hasSettled ? figure.value : model.seenFigure(figure.name) ?? figure.value
                StatCard(
                    figure.figure(shown), value: shown ?? 0, unit: figure.unit(shown), label: figure.label, delta: figure.delta,
                    basis: figure.basis
                )
                .accessibilityValue(figure.spokenDelta ?? "")
            }
        }
    }

    private var activityCard: some View {
        let shape = RoundedRectangle(cornerRadius: Radius.card, style: .continuous)
        return VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .firstTextBaseline) {
                Text("Activity")
                    .textRole(.headline)
                    .foregroundStyle(Palette.Ink.primary)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                Text("Any day you write counts")
                    .textRole(.caption)
                    .font(.system(size: 12))
                    .foregroundStyle(Palette.Ink.tertiary)
            }
            ViewThatFits(in: .horizontal) {
                ForEach(Metrics.Hub.activityWeeks, id: \.self) { weeks in
                    ActivityGridView(log: activity.log, today: currentDay, weeks: weeks)
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 16)
        .padding(.bottom, 20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(shape.fill(Palette.Surface.card))
        .overlay(shape.strokeBorder(Palette.Line.hairline, lineWidth: 0.5))
    }

    private var rangeMenu: some View {
        Menu {
            Picker("Range", selection: $model.progressRange) {
                ForEach(ProgressRange.allCases) { Text($0.title).tag($0) }
            }
            .pickerStyle(.inline)
            .labelsHidden()
        } label: {
            HStack(spacing: 6) {
                Text(model.progressRange.title)
                Image(systemName: "chevron.up.chevron.down").font(.system(size: 9, weight: .semibold))
            }
        }
        .menuStyle(.button)
        .menuIndicator(.hidden)
        .buttonStyle(.pill(.ghost, size: .small))
        .fixedSize()
        .accessibilityLabel("Range")
        .accessibilityValue(model.progressRange.title)
    }

    private func settle(_ figures: [ProgressFigure]) async {
        guard !hasSettled else {
            model.noteSeen(seen(figures))
            return
        }
        let changes = figures.contains { figure in model.seenFigure(figure.name).map { $0 != figure.value } ?? false }
        if changes && !reduceMotion { try? await Task.sleep(for: .seconds(Motion.pageStagger * 4 + 0.2)) }
        withAnimation(Motion.adaptive(Motion.count, reduceMotion: reduceMotion)) { hasSettled = true }
        model.noteSeen(seen(figures))
    }

    private func seen(_ figures: [ProgressFigure]) -> [String: Double] {
        Dictionary(uniqueKeysWithValues: figures.compactMap { figure in figure.value.map { (figure.name, $0) } })
    }
}
