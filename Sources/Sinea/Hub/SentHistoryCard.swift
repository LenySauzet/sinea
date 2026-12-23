import SineaCore
import SwiftUI

struct SentHistoryCard: View {
    let history: SentHistory
    let isEnabled: Bool
    let today: Day
    let openPrivacy: () -> Void
    let openKeyboard: () -> Void
    @State private var shown = Metrics.Home.historyPage
    @Environment(ToastHost.self) private var toasts: ToastHost?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
            content
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .ribbonFlourish(isEnabled && history.isLoaded && history.texts.isEmpty)
        .cardSurface()
    }

    private var header: some View {
        HStack(alignment: .firstTextBaseline) {
            Text("History")
                .textRole(.headline)
                .foregroundStyle(Palette.Ink.primary)
                .accessibilityAddTraits(.isHeader)
            Spacer()
            Text("Kept on this Mac")
                .textRole(.caption)
                .foregroundStyle(Palette.Ink.tertiary)
        }
        .padding(.horizontal, 20)
        .padding(.top, 16)
        .padding(.bottom, 4)
    }

    @ViewBuilder
    private var content: some View {
        if !isEnabled {
            disabled
        } else if !history.isLoaded {
            Color.clear.frame(height: 120)
        } else if history.texts.isEmpty {
            EmptyHero(title: "Nothing sent yet", caption: "What you send with Sinea shows up here, newest first.") {
                Button("Open Keyboard", action: openKeyboard).buttonStyle(.pill(.primary))
            }
        } else {
            list
        }
    }

    private var disabled: some View {
        VStack(alignment: .leading, spacing: Space.s) {
            Text("History is off")
                .displayRole(.card)
                .foregroundStyle(Palette.Ink.primary)
            Text("Turn on “Keep traces and sent texts” in Privacy to find what you send here. It never leaves this Mac.")
                .textRole(.callout)
                .foregroundStyle(Palette.Ink.secondary)
                .fixedSize(horizontal: false, vertical: true)
            Button("Open Privacy Settings", action: openPrivacy)
                .buttonStyle(.pill(.ghost, size: .small))
                .padding(.top, Space.s)
        }
        .padding(.horizontal, 20)
        .padding(.top, Space.l)
        .padding(.bottom, 22)
    }

    private var list: some View {
        let days = SentDay.group(Array(history.texts.prefix(shown)))
        return LazyVStack(alignment: .leading, spacing: 0) {
            ForEach(days) { day in
                Text(DisplayFormat.day(day.day, today: today))
                    .displayRole(.quote)
                    .foregroundStyle(Palette.Ink.secondary)
                    .padding(.horizontal, 14)
                    .padding(.top, Space.l)
                    .padding(.bottom, Space.xs)
                    .accessibilityAddTraits(.isHeader)
                ForEach(day.texts, id: \.self) { text in
                    SentRow(text: text) { remove(text) }
                }
            }
            if history.texts.count > shown {
                Button("Show More") { shown += Metrics.Home.historyPage }
                    .buttonStyle(.pill(.quiet, size: .small))
                    .frame(maxWidth: .infinity)
                    .padding(.top, Space.s)
            }
        }
        .animation(Motion.adaptive(Motion.resort, reduceMotion: reduceMotion), value: history.texts)
        .padding(.horizontal, 6)
        .padding(.bottom, Space.m)
    }

    private func remove(_ text: SentText) {
        history.remove(text)
        toasts?.show(
            Toast(
                "Deleted from history", symbol: "trash.circle.fill",
                action: Toast.Action(title: "Undo") { [history] in history.restore(text) }))
    }
}
