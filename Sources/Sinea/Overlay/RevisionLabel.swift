import SwiftUI

struct RevisionLabel: View {
    var isSpinning = true

    var body: some View {
        HStack(spacing: 7) {
            Text("Cleaning up…")
                .foregroundStyle(Palette.secondaryText)
            SpinningSparkle(isSpinning: isSpinning)
        }
        .font(.system(size: 11.5, weight: .medium))
        .lineLimit(1)
        .fixedSize()
        .padding(.leading, Metrics.pillLabelInset)
        .padding(.trailing, Metrics.pillLabelInset - 3)
    }
}

private struct SpinningSparkle: View {
    private static let turnsPerSecond = 0.45

    let isSpinning: Bool

    var body: some View {
        TimelineView(.animation(paused: !isSpinning)) { context in
            let time = context.date.timeIntervalSinceReferenceDate
            Image(systemName: "sparkle")
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.white, Palette.trailEnd, Palette.trailMiddle], startPoint: .topLeading, endPoint: .bottomTrailing)
                )
                .rotationEffect(.degrees(context.date.turnProgress(turnsPerSecond: Self.turnsPerSecond) * 360))
                .scaleEffect(1 + 0.1 * sin(time * 2.4))
        }
    }
}
