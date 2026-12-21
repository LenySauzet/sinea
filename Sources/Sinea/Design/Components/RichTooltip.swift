import SwiftUI

struct RichTooltip: ViewModifier {
    let text: String
    var keys: [String] = []
    var alignment = Alignment.top
    @State private var isShown = false
    @State private var pending: Task<Void, Never>?
    @Environment(\.pinnedInteraction) private var pinned
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        let shown = pinned?.isHovered ?? isShown
        let above = alignment.vertical != .bottom
        let lift = TooltipBubble.height + 6
        content
            .onHover { hovering in hovering ? schedule() : hide() }
            .simultaneousGesture(TapGesture().onEnded { hide() })
            .onDisappear { hide() }
            .overlay(alignment: alignment) {
                if shown {
                    TooltipBubble(text: text, keys: keys)
                        .fixedSize()
                        .offset(y: above ? -lift : lift)
                        .transition(
                            reduceMotion ? .opacity : .opacity.combined(with: .offset(y: above ? 4 : -4)).animation(Motion.tooltipIn)
                        )
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }
            }
            .zIndex(shown ? 1 : 0)
            .accessibilityHint(text)
    }

    private func schedule() {
        pending?.cancel()
        guard !isShown else { return }
        if TooltipClock.skipsDelay {
            show(animated: false)
            return
        }
        pending = Task {
            try? await Task.sleep(for: .seconds(Motion.tooltipDelay))
            guard !Task.isCancelled else { return }
            show(animated: true)
        }
    }

    private func show(animated: Bool) {
        TooltipClock.didShow()
        withAnimation(animated ? Motion.tooltipIn : nil) { isShown = true }
    }

    private func hide() {
        pending?.cancel()
        pending = nil
        guard isShown else { return }
        TooltipClock.didHide()
        withAnimation(Motion.tooltipIn) { isShown = false }
    }
}
