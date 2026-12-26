import SineaCore
import SwiftUI

struct PracticeFigures: View {
    let log: PracticeLog
    let streak: Int

    var body: some View {
        let session = log.lastSession
        let sentences = DisplayFormat.counted(session?.attempts.count ?? 0, "sentence", "sentences")
        HStack(spacing: 12) {
            StatCard(
                DisplayFormat.count(DisplayFormat.percentage(session?.accuracy ?? 0)), value: session?.accuracy ?? 0, unit: "%",
                label: "session accuracy", basis: "Words Sinea read as written, over the \(sentences) of your last session")
            StatCard(
                DisplayFormat.count(Int((session?.wordsPerMinute ?? 0).rounded())), value: session?.wordsPerMinute ?? 0, unit: "wpm",
                label: "session speed",
                basis: "Words read correctly per minute of tracing, over the \(sentences) of your last session")
            StatCard(
                DisplayFormat.count(log.mastered), value: Double(log.mastered), label: "sentences mastered",
                basis: "Sentences you have traced perfectly at least once")
            StatCard(
                DisplayFormat.count(streak), value: Double(streak), unit: streak == 1 ? "day" : "days", label: "practice streak",
                basis: "Days in a row with at least one sentence traced")
        }
    }
}
