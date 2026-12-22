import SwiftUI

struct SidebarHoverHighlight: View {
    let rect: CGRect?
    let fill: Color
    @State private var shown = CGRect.zero
    @State private var isVisible = false
    @State private var travels = 0
    @State private var isLeaving = false
    @State private var linger: Task<Void, Never>?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        RoundedRectangle(cornerRadius: Radius.row, style: .continuous)
            .fill(fill)
            .frame(width: shown.width, height: shown.height)
            .keyframeAnimator(initialValue: 1.0, trigger: travels) { pill, scale in
                pill.scaleEffect(scale)
            } keyframes: { _ in
                CubicKeyframe(Motion.selectionDip, duration: Motion.selectionDipDown)
                SpringKeyframe(1, duration: Motion.selectionDipUp, spring: .smooth)
            }
            .offset(x: shown.minX, y: shown.minY)
            .opacity(isVisible ? 1 : 0)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
            .onChange(of: rect, initial: true) { update(rect) }
            .onDisappear { linger?.cancel() }
    }

    private func update(_ rect: CGRect?) {
        linger?.cancel()
        guard let rect else {
            linger = Task {
                try? await Task.sleep(for: Motion.hoverLinger)
                guard !Task.isCancelled else { return }
                isLeaving = true
                withAnimation(Motion.adaptive(Motion.hoverOut, reduceMotion: reduceMotion)) { isVisible = false }
            }
            return
        }
        if isVisible && !isLeaving && !reduceMotion && isNeighbour(rect) {
            if rect.minY != shown.minY { travels += 1 }
            withAnimation(Motion.hoverTravel) { shown = rect }
            return
        }
        isLeaving = false
        var still = Transaction()
        still.disablesAnimations = true
        withTransaction(still) {
            shown = rect
            isVisible = false
        }
        Task { @MainActor in
            withAnimation(Motion.adaptive(Motion.hoverIn, reduceMotion: reduceMotion)) { isVisible = true }
        }
    }

    private func isNeighbour(_ rect: CGRect) -> Bool {
        abs(rect.minY - shown.minY) <= shown.height * 1.5
    }
}
