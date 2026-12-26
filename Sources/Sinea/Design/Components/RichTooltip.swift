import SwiftUI

struct RichTooltip: ViewModifier {
    let text: String
    var keys: [String] = []
    var alignment = Alignment.top
    var isEnabled = true
    @State private var isShown = false
    @State private var pending: Task<Void, Never>?
    @Environment(\.pinnedInteraction) private var pinned
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.isScrolling) private var isScrolling
    @Environment(\.tooltipBounds) private var bounds

    func body(content: Content) -> some View {
        let shown = isEnabled && (pinned?.isHovered ?? isShown)
        let beside = alignment == .trailing
        let above = alignment.vertical != .bottom
        let lift = beside ? 0 : TooltipBubble.height + 6
        content
            .onHover { hovering in hovering && isEnabled && !isScrolling ? schedule() : hide() }
            .simultaneousGesture(TapGesture().onEnded { hide() })
            .onDisappear { hide() }
            .overlay(alignment: alignment) {
                if shown {
                    TooltipBubble(text: text, keys: keys)
                        .fixedSize()
                        .frame(width: beside ? 0 : nil, alignment: .leading)
                        .offset(x: beside ? 8 : 0, y: above ? -lift : lift)
                        .visualEffect { [bounds = bounds.insetBy(dx: Metrics.tooltipMargin, dy: 0)] content, proxy in
                            content.offset(x: Self.shift(proxy.frame(in: .global), into: bounds))
                        }
                        .transition(
                            reduceMotion
                                ? .opacity : .opacity.combined(with: drift(beside: beside, above: above)).animation(Motion.tooltipIn)
                        )
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }
            }
            .zIndex(shown ? 1 : 0)
            .accessibilityHint(isEnabled ? text : "")
    }

    private nonisolated static func shift(_ frame: CGRect, into bounds: CGRect) -> CGFloat {
        guard !bounds.isInfinite, !bounds.isNull, !frame.isNull else { return 0 }
        if frame.maxX > bounds.maxX { return max(bounds.maxX - frame.maxX, bounds.minX - frame.minX) }
        return frame.minX < bounds.minX ? bounds.minX - frame.minX : 0
    }

    private func drift(beside: Bool, above: Bool) -> AnyTransition {
        if beside { return .offset(x: -4) }
        return .offset(y: above ? 4 : -4)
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
