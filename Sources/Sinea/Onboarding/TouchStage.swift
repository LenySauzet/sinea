import SineaCore
import SwiftUI

struct TouchStage: View {
    private static let aspectRatio: CGFloat = 1.6
    private static let fingerSize: CGFloat = 13

    let check: TrackpadCheck

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            ZStack(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.16), lineWidth: 1)
                Canvas { context, size in
                    for tail in check.tails where tail.count > 1 {
                        var path = Path()
                        path.addLines(tail.map { location(of: $0, in: size) })
                        let start = location(of: tail[0], in: size)
                        let end = location(of: tail[tail.count - 1], in: size)
                        context.stroke(
                            path, with: .linearGradient(Palette.trailGradient, startPoint: start, endPoint: end),
                            style: StrokeStyle(lineWidth: 4, lineCap: .round, lineJoin: .round))
                    }
                }
                ForEach(Array(check.fingers.enumerated()), id: \.offset) { _, finger in
                    Circle()
                        .fill(Color.white.opacity(0.92))
                        .frame(width: Self.fingerSize, height: Self.fingerSize)
                        .position(location(of: finger, in: size))
                }
                if check.fingers.isEmpty {
                    Text(check.hasReadContact ? "Swipe down with three fingers" : "Rest three fingers here")
                        .textRole(.callout)
                        .foregroundStyle(Palette.Ink.onWellSecondary)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
        }
        .aspectRatio(Self.aspectRatio, contentMode: .fit)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Trackpad")
        .accessibilityValue(check.fingers.isEmpty ? "No fingers" : "\(check.fingers.count) fingers")
    }

    private func location(of point: Point, in size: CGSize) -> CGPoint {
        CGPoint(x: CGFloat(point.x) * size.width, y: (1 - CGFloat(point.y)) * size.height)
    }
}
