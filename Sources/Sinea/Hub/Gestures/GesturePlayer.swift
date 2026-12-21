import SwiftUI

struct GesturePlayer: View {
    let demo: GestureDemo
    let isPlaying: Bool
    var loops = true
    @State private var start = Date.now
    @Environment(\.appearsActive) private var appearsActive

    var body: some View {
        Group {
            if isPlaying {
                TimelineView(.animation(minimumInterval: 1.0 / 60, paused: !appearsActive)) { context in
                    let elapsed = max(context.date.timeIntervalSince(start), 0)
                    GestureScene(
                        demo: demo, time: loops ? elapsed : min(elapsed, demo.loopDuration - GestureChoreography.stripFadeOut - 0.01))
                }
            } else {
                GestureScene(demo: demo, time: nil)
            }
        }
        .onChange(of: isPlaying, initial: true) { start = .now }
        .onChange(of: demo) { start = .now }
    }
}
