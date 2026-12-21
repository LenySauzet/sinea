import SwiftUI

struct ProgressSection: View {
    let activity: ActivityStore
    let stats: StatsStore
    let openKeyboard: () -> Void
    let seeGestures: () -> Void

    var body: some View {
        if let rate = stats.stats.firstTryRate {
            HubPage {
                Text(rate.formatted(.percent.precision(.fractionLength(0))))
                    .textRole(.hero)
                    .foregroundStyle(Palette.Ink.primary)
                if let wordsPerMinute = stats.stats.wordsPerMinute {
                    Text("\(wordsPerMinute) wpm").textRole(.figure).foregroundStyle(Palette.Ink.primary)
                }
            }
        } else {
            ContentUnavailableView {
                Text("Your progress shows up here")
            } description: {
                Text("Write a few sentences. After about 50 traced words you’ll see how often Sinea gets them right on the first try.")
            } actions: {
                Button("Open Keyboard", action: openKeyboard).buttonStyle(.borderedProminent)
                Button("See Gestures", action: seeGestures)
            }
        }
    }
}
