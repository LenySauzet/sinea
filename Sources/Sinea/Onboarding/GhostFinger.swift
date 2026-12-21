import SwiftUI

struct GhostFinger: View {
    private static let liftDuration = 0.2

    let position: CGPoint?
    @State private var point = CGPoint.zero
    @State private var down: Date?
    @State private var up: Date?

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 60, paused: down == nil)) { context in
            Canvas { canvas, _ in
                guard let down else { return }
                let elapsed = context.date.timeIntervalSince(down)
                let lift = up.map { Easing.easeIn(Easing.segment(context.date.timeIntervalSince($0), 0, Self.liftDuration)) } ?? 0
                GestureCanvas.drawRipple(Ripple(center: point, progress: Easing.segment(elapsed, 0.04, 0.42)), in: &canvas)
                GestureCanvas.drawFinger(
                    Finger(
                        position: point,
                        scale: (1.18 - 0.18 * Easing.spring(elapsed: elapsed, duration: 0.28, bounce: 0.18)) * (1 - 0.18 * lift),
                        opacity: min(Easing.segment(elapsed, 0, 0.18) * 1.8, 1) * (1 - lift), glow: 0.5 * (1 - lift)),
                    in: &canvas)
            }
        }
        .onChange(of: position, initial: true) { _, position in
            if let position {
                if down == nil || up != nil {
                    down = .now
                    up = nil
                }
                point = position
            } else if down != nil, up == nil {
                up = .now
            }
        }
        .task(id: up) {
            guard let lifted = up else { return }
            try? await Task.sleep(for: .seconds(Self.liftDuration + 0.05))
            if up == lifted {
                down = nil
                up = nil
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
