import SwiftUI

struct TouchStage: View {
    private static let aspectRatio: CGFloat = 1.6
    private static let demos: [GestureDemo] = [.openAnywhere, .close]

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var start = Date.now

    var body: some View {
        TimelineView(.animation(paused: reduceMotion)) { context in
            let (demo, time) = moment(at: context.date.timeIntervalSince(start))
            Canvas { canvas, size in
                let pad = CGRect(origin: .zero, size: size).insetBy(dx: 1, dy: 1)
                GestureCanvas.drawPad(pad, in: &canvas)
                let choreography = GestureChoreography(demo: demo, layout: TrackpadLayout(pad: pad))
                let frame = reduceMotion ? choreography.restingFrame : choreography.frame(at: time)
                GestureCanvas.draw(frame, of: choreography, in: &canvas)
            }
            .overlay(alignment: .bottom) {
                Text(demo == .close ? "Two fingers down to close" : "Three fingers down to open")
                    .textRole(.callout)
                    .foregroundStyle(Palette.Ink.onWellSecondary)
                    .contentTransition(.opacity)
                    .padding(.bottom, Space.m)
                    .animation(Motion.adaptive(Motion.state, reduceMotion: reduceMotion), value: demo)
            }
        }
        .aspectRatio(Self.aspectRatio, contentMode: .fit)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Three fingers swipe down to open Sinea, two fingers swipe down to close it")
    }

    private func moment(at elapsed: Double) -> (GestureDemo, Double) {
        let cycle = Self.demos.reduce(0) { $0 + $1.loopDuration }
        var t = elapsed.truncatingRemainder(dividingBy: cycle)
        for demo in Self.demos {
            if t < demo.loopDuration { return (demo, t) }
            t -= demo.loopDuration
        }
        return (Self.demos[0], 0)
    }
}
