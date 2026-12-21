import SwiftUI

struct HeroStatement: View {
    let summary: ProgressSummary

    var body: some View {
        if let rate = summary.firstTryRate {
            VStack(alignment: .leading, spacing: Space.s) {
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    Text(DisplayFormat.percent(rate))
                        .textRole(.hero)
                        .foregroundStyle(Palette.Ink.primary)
                        .contentTransition(.numericText(value: rate))
                    Text("of traced words were right\non the first try")
                        .font(.system(size: 17))
                        .tracking(-0.2)
                        .lineSpacing(1)
                        .foregroundStyle(Palette.Ink.secondary)
                        .fixedSize()
                }
                Text(summary.basis)
                    .textRole(.callout)
                    .foregroundStyle(Palette.Ink.tertiary)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(summary.spokenHero)
        } else {
            Text(summary.missingRate)
                .textRole(.body)
                .foregroundStyle(Palette.Ink.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
