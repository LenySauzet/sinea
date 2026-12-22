import SwiftUI

struct TouchStage: View {
    private static let aspectRatio: CGFloat = 1.6
    private static let demo = GestureDemo.openAnywhere

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var start = Date.now

    var body: some View {
        TimelineView(.animation(paused: reduceMotion)) { context in
            Canvas { canvas, size in
                let pad = CGRect(origin: .zero, size: size).insetBy(dx: 1, dy: 1)
                GestureCanvas.drawPad(pad, in: &canvas)
                let choreography = GestureChoreography(demo: Self.demo, layout: TrackpadLayout(pad: pad))
                let frame = reduceMotion ? choreography.restingFrame : choreography.frame(at: context.date.timeIntervalSince(start))
                GestureCanvas.draw(frame, of: choreography, in: &canvas)
            }
        }
        .overlay(alignment: .bottom) {
            Text("Swipe down with three fingers")
                .textRole(.callout)
                .foregroundStyle(Palette.Ink.onWellSecondary)
                .padding(.bottom, Space.m)
        }
        .aspectRatio(Self.aspectRatio, contentMode: .fit)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Three fingers swiping down on the trackpad")
    }
}
