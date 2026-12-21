import SineaCore
import SwiftUI

struct ProgressSection: View {
    @Bindable var model: HubModel
    let activity: ActivityStore
    let openKeyboard: () -> Void
    let seeGestures: () -> Void
    var today: Day?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var currentDay: Day {
        today ?? activity.day(of: .now)
    }

    private var summary: ProgressSummary {
        ProgressSummary(log: activity.log, range: model.progressRange, today: currentDay)
    }

    var body: some View {
        let summary = summary
        if summary.hasHistory {
            HubPage {
                VStack(alignment: .leading, spacing: 0) {
                    HeroStatement(summary: summary)
                    if !summary.facts.isEmpty {
                        FactRow(facts: summary.facts).padding(.top, Space.xxl)
                    }
                }
                .animation(Motion.adaptive(Motion.count, reduceMotion: reduceMotion), value: model.progressRange)
                VStack(alignment: .leading, spacing: 0) {
                    SectionHeader("Activity")
                    ActivityGridView(log: activity.log, today: currentDay)
                }
                let milestones = activity.log.milestones
                if !milestones.isEmpty {
                    VStack(alignment: .leading, spacing: 0) {
                        SectionHeader("Milestones")
                        MilestoneList(milestones: milestones, today: currentDay)
                    }
                }
            }
            .toolbar { rangePicker(isEnabled: true) }
        } else {
            ContentUnavailableView {
                Text("Your progress shows up here").textRole(.title).foregroundStyle(Palette.Ink.primary)
            } description: {
                Text("Write a few sentences. After about 50 traced words you’ll see how often Sinea gets them right on the first try.")
            } actions: {
                Button("Open Keyboard", action: openKeyboard).buttonStyle(.borderedProminent)
                Button("See Gestures", action: seeGestures)
            }
            .background(Palette.Surface.canvas)
            .toolbar { rangePicker(isEnabled: false) }
        }
    }

    private func rangePicker(isEnabled: Bool) -> some ToolbarContent {
        ToolbarItem {
            Picker("Range", selection: $model.progressRange) {
                ForEach(ProgressRange.allCases) { Text($0.title).tag($0) }
            }
            .pickerStyle(.menu)
            .labelsHidden()
            .fixedSize()
            .disabled(!isEnabled)
        }
    }
}
