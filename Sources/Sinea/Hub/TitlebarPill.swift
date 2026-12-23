import SwiftUI

struct TitlebarPill: View {
    let notice: TitlebarNotice?
    let perform: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack(alignment: .trailing) {
            if let notice {
                Button(action: perform) {
                    HStack(spacing: 6) {
                        Image(systemName: notice.symbol)
                            .foregroundStyle(notice.isProblem ? Palette.Ink.onAccent : Palette.Signal.accentText)
                            .contentTransition(.symbolEffect(.replace))
                        Text(notice.title)
                            .contentTransition(.interpolate)
                    }
                    .font(.system(size: 12.5, weight: .medium))
                }
                .buttonStyle(.pill(notice.isProblem ? .primary : .ghost, size: .small))
                .richTooltip(notice.help, alignment: .bottom)
                .accessibilityHint(notice.help)
                .transition(reduceMotion ? .opacity : .materialize(scale: 0.86, blur: 6, anchor: .trailing))
            }
        }
        .animation(Motion.adaptive(Motion.morph, reduceMotion: reduceMotion), value: notice)
    }
}
