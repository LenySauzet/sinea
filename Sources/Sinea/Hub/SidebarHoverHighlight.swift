import SwiftUI

struct SidebarHoverHighlight: View {
    let rect: CGRect?
    @State private var shown = CGRect.zero
    @State private var isVisible = false
    @State private var linger: Task<Void, Never>?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        RoundedRectangle(cornerRadius: Radius.row, style: .continuous)
            .fill(Palette.Navigation.hover)
            .frame(width: shown.width, height: shown.height)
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
                withAnimation(Motion.adaptive(Motion.hoverOut, reduceMotion: reduceMotion)) { isVisible = false }
            }
            return
        }
        if isVisible && !reduceMotion {
            withAnimation(Motion.hoverTravel) { shown = rect }
        } else {
            var still = Transaction()
            still.disablesAnimations = true
            withTransaction(still) { shown = rect }
        }
        withAnimation(Motion.adaptive(Motion.hoverIn, reduceMotion: reduceMotion)) { isVisible = true }
    }
}
