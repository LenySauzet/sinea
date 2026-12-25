import SineaCore
import SwiftUI

struct InsightsSection: View {
    @Bindable var model: HubModel
    let activity: ActivityStore
    let openKeyboard: () -> Void
    let seeGestures: () -> Void
    var today: Day?
    @State private var hasSettled = false
    @State private var showsRanges = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var currentDay: Day {
        today ?? activity.day(of: .now)
    }

    var body: some View {
        let summary = InsightsSummary(log: activity.log, range: model.insightsRange, today: currentDay)
        HubPage(width: .fill) {
            PageHeader("Insights") {
                if summary.hasHistory { rangeMenu }
            }
            .pageEntrance(0)
            if summary.hasHistory {
                if let milestone = activity.log.milestones.first {
                    Banner(plate: .insights, headline: milestone.headline, message: milestone.message)
                        .pageEntrance(1)
                }
                figures(summary)
                    .zIndex(1)
                    .pageEntrance(2)
            } else {
                Banner(
                    plate: .insights, headline: "Your progress *starts here.*",
                    message:
                        "Write a few sentences. After about \(InsightsSummary.minimumTracedWords) traced words you’ll see how often Sinea gets them right on the first try.",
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

    private func figures(_ summary: InsightsSummary) -> some View {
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
        Button {
            showsRanges.toggle()
        } label: {
            HStack(spacing: 6) {
                Text(model.insightsRange.title)
                Image(systemName: "chevron.up.chevron.down").font(.system(size: 9, weight: .semibold))
            }
        }
        .buttonStyle(.pill(.ghost, size: .small))
        .fixedSize()
        .accessibilityLabel("Range")
        .accessibilityValue(model.insightsRange.title)
        .hubPopover(isPresented: $showsRanges, label: "Range") {
            HubMenu(items: rangeItems, highlighted: model.insightsRange.rawValue) { showsRanges = false }
        }
    }

    private var rangeItems: [MenuItem] {
        InsightsRange.allCases.map { range in
            MenuItem(
                id: range.rawValue, title: range.title, isChecked: range == model.insightsRange,
                kind: .action { model.insightsRange = range })
        }
    }

    private func settle(_ figures: [InsightsFigure]) async {
        guard !hasSettled else {
            model.noteSeen(seen(figures))
            return
        }
        let changes = figures.contains { figure in model.seenFigure(figure.name).map { $0 != figure.value } ?? false }
        if changes && !reduceMotion { try? await Task.sleep(for: .seconds(Motion.pageStagger * 4 + 0.2)) }
        withAnimation(Motion.adaptive(Motion.count, reduceMotion: reduceMotion)) { hasSettled = true }
        model.noteSeen(seen(figures))
    }

    private func seen(_ figures: [InsightsFigure]) -> [String: Double] {
        Dictionary(uniqueKeysWithValues: figures.compactMap { figure in figure.value.map { (figure.name, $0) } })
    }
}
