import SineaCore
import SwiftUI

struct SentHistoryList: View {
    let history: SentHistory
    let isEnabled: Bool
    let today: Day
    @Binding var query: String
    var isSearchFocused: FocusState<Bool>.Binding
    let openPrivacy: () -> Void
    let openKeyboard: () -> Void
    @State private var shown = Metrics.Home.historyPage
    @Environment(ToastHost.self) private var toasts: ToastHost?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var hasTexts: Bool {
        isEnabled && history.isLoaded && !history.texts.isEmpty
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
            content
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var header: some View {
        HStack(alignment: .center, spacing: Space.m) {
            VStack(alignment: .leading, spacing: 2) {
                Text("History")
                    .displayRole(.card)
                    .foregroundStyle(Palette.Ink.primary)
                    .accessibilityAddTraits(.isHeader)
                Text("Kept on this Mac, newest first")
                    .textRole(.caption)
                    .foregroundStyle(Palette.Ink.tertiary)
            }
            Spacer(minLength: Space.m)
            if hasTexts {
                SearchField(prompt: "Search history", text: $query, isFocused: isSearchFocused)
            }
        }
        .padding(.bottom, Space.xs)
    }

    @ViewBuilder
    private var content: some View {
        if !isEnabled {
            disabled.padding(.top, Space.m)
        } else if !history.isLoaded {
            Color.clear.frame(height: 120)
        } else if history.texts.isEmpty {
            EmptyHero(title: "Nothing sent yet", caption: "What you send with Sinea shows up here, newest first.") {
                Button("Open Keyboard", action: openKeyboard).buttonStyle(.pill(.primary))
            }
            .ribbonFlourish(true)
            .cardSurface()
            .padding(.top, Space.m)
        } else {
            list(history.texts(matching: query))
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
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardSurface()
    }

    @ViewBuilder
    private func list(_ matches: [SentText]) -> some View {
        if matches.isEmpty {
            noResults
        } else {
            LazyVStack(alignment: .leading, spacing: 0) {
                ForEach(SentDay.group(Array(matches.prefix(shown)))) { day in
                    dayHeader(day)
                    dayCard(day)
                }
                if matches.count > shown {
                    Button("Show More") { shown += Metrics.Home.historyPage }
                        .buttonStyle(.pill(.quiet, size: .small))
                        .frame(maxWidth: .infinity)
                        .padding(.top, Space.l)
                }
            }
            .animation(Motion.adaptive(Motion.resort, reduceMotion: reduceMotion), value: matches)
        }
    }

    private func dayHeader(_ day: SentDay) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(DisplayFormat.day(day.day, today: today))
                .textRole(.overline)
                .textCase(.uppercase)
                .foregroundStyle(Palette.Ink.secondary)
                .accessibilityAddTraits(.isHeader)
            Spacer()
            Text(DisplayFormat.counted(day.texts.count, "text", "texts"))
                .textRole(.caption)
                .foregroundStyle(Palette.Ink.tertiary)
        }
        .padding(.horizontal, Space.xs)
        .padding(.top, Metrics.Home.dayGap)
        .padding(.bottom, Space.s)
    }

    private func dayCard(_ day: SentDay) -> some View {
        VStack(spacing: 0) {
            ForEach(Array(day.texts.enumerated()), id: \.element) { index, text in
                if index > 0 {
                    Rectangle()
                        .fill(Palette.Line.hairline)
                        .frame(height: 0.5)
                        .padding(.horizontal, 14)
                }
                SentRow(text: text) { remove(text) }
            }
        }
        .padding(4)
        .cardSurface()
    }

    private var noResults: some View {
        VStack(spacing: Space.s) {
            Text("No results for “\(query.trimmingCharacters(in: .whitespaces))”")
                .textRole(.headline)
                .foregroundStyle(Palette.Ink.primary)
            Text("Search looks in what you sent and in what you traced.")
                .textRole(.callout)
                .foregroundStyle(Palette.Ink.secondary)
            Button("Clear Search") { query = "" }
                .buttonStyle(.pill(.ghost, size: .small))
                .padding(.top, Space.xs)
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
        .cardSurface()
        .padding(.top, Metrics.Home.dayGap)
    }

    private func remove(_ text: SentText) {
        history.remove(text)
        toasts?.show(
            Toast(
                "Deleted from history", symbol: "trash.circle.fill",
                action: Toast.Action(title: "Undo") { [history] in history.restore(text) }))
    }
}
