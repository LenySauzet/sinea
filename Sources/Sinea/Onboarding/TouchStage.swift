import SineaCore
import SwiftUI

struct TouchStage: View {
    private static let aspectRatio: CGFloat = 1.6
    private static let hint = GestureDemo.openAnywhere

    let check: TrackpadCheck
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.appearsActive) private var appearsActive
    @State private var hintStart = Date.now

    private var showsHint: Bool {
        check.fingers.isEmpty && !check.hasSwiped
    }

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 60, paused: reduceMotion || !appearsActive || !showsHint)) { context in
            Canvas { canvas, size in
                let pad = CGRect(origin: .zero, size: size).insetBy(dx: 1, dy: 1)
                GestureCanvas.drawPad(pad, in: &canvas)
                if showsHint {
                    let choreography = GestureChoreography(demo: Self.hint, layout: TrackpadLayout(pad: pad))
                    let frame =
                        reduceMotion ? choreography.restingFrame : choreography.frame(at: context.date.timeIntervalSince(hintStart))
                    canvas.opacity = 0.45
                    GestureCanvas.draw(frame, of: choreography, in: &canvas)
                    canvas.opacity = 1
                }
                for tail in check.tails where tail.count > 1 {
                    CometTrail(points: tail.map { location(of: $0, in: size) }).draw(in: canvas)
                }
                for finger in check.fingers {
                    GestureCanvas.drawFinger(Finger(position: location(of: finger, in: size), glow: 0.5), in: &canvas)
                }
            }
        }
        .overlay(alignment: .bottom) {
            if check.fingers.isEmpty {
                Text(check.hasReadContact ? "Swipe down with three fingers" : "Rest three fingers here")
                    .textRole(.callout)
                    .foregroundStyle(Palette.Ink.onWellSecondary)
                    .padding(.bottom, Space.m)
            }
        }
        .aspectRatio(Self.aspectRatio, contentMode: .fit)
        .onChange(of: showsHint) { if $1 { hintStart = .now } }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Trackpad")
        .accessibilityValue(check.fingers.isEmpty ? "No fingers" : "\(check.fingers.count) fingers")
    }

    private func location(of point: Point, in size: CGSize) -> CGPoint {
        CGPoint(x: CGFloat(point.x) * size.width, y: (1 - CGFloat(point.y)) * size.height)
    }
}
