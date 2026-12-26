import SwiftUI

struct TouchStage: View {
    private static let demos: [GestureDemo] = [.openAnywhere, .close]

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var start = Date.now

    var body: some View {
        TimelineView(.animation(paused: reduceMotion)) { context in
            let (demo, time) = moment(at: context.date.timeIntervalSince(start))
            VStack(spacing: Space.s) {
                GeometryReader { proxy in
                    let scale = min(proxy.size.width / GestureScene.size.width, proxy.size.height / GestureScene.size.height)
                    GestureScene(demo: demo, time: reduceMotion ? nil : time)
                        .scaleEffect(scale)
                        .frame(width: proxy.size.width, height: proxy.size.height)
                }
                Text(caption(demo, at: time))
                    .textRole(.callout)
                    .foregroundStyle(Palette.Ink.onWellSecondary)
                    .contentTransition(.opacity)
                    .animation(Motion.adaptive(Motion.state, reduceMotion: reduceMotion), value: demo)
            }
            .padding(.vertical, Space.m)
        }
        .background {
            StageSpotlight().clipShape(RoundedRectangle(cornerRadius: Radius.stage, style: .continuous))
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Three fingers swipe down to open Sinea, two fingers swipe down or a click outside closes it")
    }

    private func caption(_ demo: GestureDemo, at time: Double) -> String {
        guard demo == .close else { return "Three fingers down to open" }
        return time < demo.beatDuration ? "Two fingers down to close" : "Or click outside to close"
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
