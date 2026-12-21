import SwiftUI

struct DoneStep: View {
    let model: OnboardingModel
    let settings: SettingsStore
    let openHub: (HubSection) -> Void

    var body: some View {
        VStack(spacing: Space.l) {
            if model.isReduced {
                rows(
                    model.skippedSteps.map { step in
                        (step.resumeSymbol, step.resumeTitle, step.resumeDetail, { model.resume(step) })
                    })
            } else {
                if let sentence = model.firstSentence {
                    KeepsakeCard(sentence: sentence)
                }
                rows([
                    (Symbol.practice, HubSection.practice.title, "A few sentences a day build speed and accuracy", { openHub(.practice) }),
                    (Symbol.gestures, HubSection.gestures.title, "Every swipe, tap and key, with a short demo", { openHub(.gestures) }),
                ])
            }
        }
    }

    private func rows(_ items: [(symbol: String, title: String, detail: String, action: () -> Void)]) -> some View {
        VStack(spacing: 0) {
            ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                if index > 0 { Divider().overlay(Palette.Line.separator).padding(.leading, 50) }
                LinkRow(symbol: item.symbol, title: item.title, detail: item.detail, action: item.action)
            }
        }
        .background(RoundedRectangle(cornerRadius: Radius.card, style: .continuous).fill(Palette.Surface.card))
        .clipShape(RoundedRectangle(cornerRadius: Radius.card, style: .continuous))
    }
}
