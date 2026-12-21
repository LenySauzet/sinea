import SwiftUI

struct TrackpadDemo: View {
    static let size = CGSize(width: 120, height: 76)
    private static let spread: CGFloat = 19
    private static let dot: CGFloat = 13
    private static let finger = Color.white.opacity(0.92)

    let motion: GestureMotion
    let isPlaying: Bool
    var replay = 0
    @State private var start = Date.now

    var body: some View {
        Group {
            if isPlaying {
                TimelineView(.animation) { context in
                    frame(
                        GestureMotion.progress(
                            after: context.date.timeIntervalSince(start), loop: Motion.gestureLoop, rest: Motion.gestureRest))
                }
            } else {
                frame(1)
            }
        }
        .frame(width: Self.size.width, height: Self.size.height)
        .onChange(of: isPlaying) { start = .now }
        .onChange(of: replay) { start = .now }
        .accessibilityHidden(true)
    }

    @ViewBuilder
    private func frame(_ progress: Double) -> some View {
        if case .keys(let keys) = motion {
            HStack(spacing: Space.xs) {
                ForEach(keys, id: \.self) { key in
                    KeyGlyph(content: .text(key), isProminent: progress > 0.3 && progress < 0.75)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(outline)
        } else {
            Canvas { context, size in
                draw(in: &context, size: size, progress: progress)
            }
            .background(outline)
        }
    }

    private var outline: some View {
        RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(Color.white.opacity(0.16), lineWidth: 1)
    }

    private func draw(in context: inout GraphicsContext, size: CGSize, progress: Double) {
        let center = CGPoint(x: size.width / 2, y: size.height / 2)
        switch motion {
        case .swipe(let fingers, let direction):
            swipe(in: &context, fingers: fingers, direction: direction, from: center, progress: progress)
        case .tap(let fingers):
            for point in row(of: fingers, at: center) {
                let pulse = min(progress / 0.6, 1)
                context.stroke(
                    circle(at: point, radius: Self.dot / 2 + 5 * pulse), with: .color(Palette.trailEnd.opacity(0.9 - 0.4 * pulse)),
                    lineWidth: 1.5)
                context.fill(circle(at: point, radius: Self.dot / 2), with: .color(Self.finger))
            }
        case .click(let fingers):
            let pressed = progress > 0.3
            for point in row(of: fingers, at: center) {
                if pressed {
                    context.fill(circle(at: point, radius: Self.dot / 2 + 5), with: .color(Palette.trailMiddle.opacity(0.35)))
                }
                context.fill(circle(at: point, radius: Self.dot / 2 * (pressed ? 0.88 : 1)), with: .color(Self.finger))
            }
        case .trace:
            stroke(Self.wordPath, in: &context, progress: progress, from: 28, to: 104)
        case .sentence:
            stroke(Self.sentencePath, in: &context, progress: progress, from: 14, to: 108)
        case .restThenMove:
            let move = max(0, (progress - 0.35) / 0.65)
            let halo = min(progress / 0.35, 1)
            let start = CGPoint(x: center.x - 18, y: center.y)
            for base in row(of: 2, at: start) {
                let end = CGPoint(x: base.x + 36 * move, y: base.y)
                tail(in: &context, from: base, to: end)
                context.fill(circle(at: end, radius: Self.dot / 2 + 4 * halo), with: .color(Palette.trailMiddle.opacity(0.3 * halo)))
                context.fill(circle(at: end, radius: Self.dot / 2), with: .color(Self.finger))
            }
        case .pill:
            let pill = CGRect(x: center.x - 20, y: size.height - 14, width: 40, height: 7)
            context.fill(Path(roundedRect: pill, cornerRadius: 3.5, style: .continuous), with: .color(.white.opacity(0.3)))
            for base in row(of: 2, at: CGPoint(x: center.x, y: pill.midY - 4)) {
                let end = CGPoint(x: base.x, y: base.y - 34 * progress)
                tail(in: &context, from: base, to: end)
                context.fill(circle(at: end, radius: Self.dot / 2), with: .color(Self.finger))
            }
        case .doubleClickWord:
            doubleClick(in: &context, center: center, progress: progress)
        case .keys:
            break
        }
    }

    private func swipe(
        in context: inout GraphicsContext, fingers: Int, direction: GestureMotion.Direction, from center: CGPoint, progress: Double
    ) {
        let delta = direction.delta
        let horizontal = delta.dx != 0
        let offsets = (0..<fingers).map { CGFloat($0) - CGFloat(fingers - 1) / 2 }
        for offset in offsets {
            let base =
                horizontal
                ? CGPoint(x: center.x - delta.dx / 2, y: center.y + offset * Self.spread)
                : CGPoint(x: center.x + offset * Self.spread, y: center.y - delta.dy / 2)
            let end = CGPoint(x: base.x + delta.dx * progress, y: base.y + delta.dy * progress)
            tail(in: &context, from: base, to: end)
            context.fill(circle(at: end, radius: Self.dot / 2), with: .color(Self.finger))
        }
    }

    private func doubleClick(in context: inout GraphicsContext, center: CGPoint, progress: Double) {
        let widths: [CGFloat] = [22, 30, 18]
        var x = center.x - (widths.reduce(0, +) + 12) / 2
        let y = center.y + 10
        for (index, width) in widths.enumerated() {
            let bar = CGRect(x: x, y: y - 3, width: width, height: 6)
            let isChosen = index == 1 && progress > 0.55
            context.fill(
                Path(roundedRect: bar, cornerRadius: 3), with: .color(isChosen ? Palette.trailMiddle.opacity(0.8) : .white.opacity(0.3)))
            x += width + 6
        }
        if progress > 0.6 {
            let shown = min((progress - 0.6) / 0.3, 1)
            for row in 0..<3 {
                let bar = CGRect(x: center.x - 18, y: center.y - 22 + CGFloat(row) * 8, width: CGFloat([34, 26, 30][row]), height: 5)
                context.fill(Path(roundedRect: bar, cornerRadius: 2.5), with: .color(.white.opacity((row == 0 ? 0.6 : 0.3) * shown)))
            }
        }
        let point = CGPoint(x: center.x + 4, y: y + 1)
        for click in [0.2, 0.42] where progress > click {
            let pulse = min((progress - click) / 0.25, 1)
            context.stroke(
                circle(at: point, radius: Self.dot / 2 + 5 * pulse), with: .color(Palette.trailEnd.opacity(0.8 - 0.5 * pulse)),
                lineWidth: 1.5)
        }
        context.fill(circle(at: point, radius: Self.dot / 2), with: .color(Self.finger))
    }

    private func stroke(_ path: Path, in context: inout GraphicsContext, progress: Double, from startX: CGFloat, to endX: CGFloat) {
        let drawn = path.trimmedPath(from: 0, to: max(progress, 0.001))
        context.stroke(
            drawn, with: .linearGradient(Palette.trailGradient, startPoint: CGPoint(x: startX, y: 0), endPoint: CGPoint(x: endX, y: 0)),
            style: StrokeStyle(lineWidth: 4, lineCap: .round, lineJoin: .round))
        if let tip = drawn.currentPoint {
            context.fill(circle(at: tip, radius: Self.dot / 2), with: .color(Self.finger))
        }
    }

    private func tail(in context: inout GraphicsContext, from start: CGPoint, to end: CGPoint) {
        guard hypot(end.x - start.x, end.y - start.y) > 1 else { return }
        var path = Path()
        path.move(to: start)
        path.addLine(to: end)
        context.stroke(
            path,
            with: .linearGradient(
                Gradient(colors: [Palette.trailStart.opacity(0), Palette.trailMiddle, Palette.trailEnd]), startPoint: start, endPoint: end),
            style: StrokeStyle(lineWidth: 6, lineCap: .round))
    }

    private func row(of fingers: Int, at center: CGPoint) -> [CGPoint] {
        (0..<fingers).map { CGPoint(x: center.x + (CGFloat($0) - CGFloat(fingers - 1) / 2) * Self.spread, y: center.y) }
    }

    private func circle(at point: CGPoint, radius: CGFloat) -> Path {
        Path(ellipseIn: CGRect(x: point.x - radius, y: point.y - radius, width: radius * 2, height: radius * 2))
    }

    private static let wordPath: Path = {
        var path = Path()
        path.move(to: CGPoint(x: 28, y: 58))
        path.addCurve(to: CGPoint(x: 70, y: 30), control1: CGPoint(x: 40, y: 20), control2: CGPoint(x: 52, y: 64))
        path.addCurve(to: CGPoint(x: 104, y: 40), control1: CGPoint(x: 84, y: 12), control2: CGPoint(x: 98, y: 28))
        return path
    }()

    private static let sentencePath: Path = {
        var path = Path()
        path.move(to: CGPoint(x: 14, y: 50))
        path.addCurve(to: CGPoint(x: 40, y: 28), control1: CGPoint(x: 20, y: 22), control2: CGPoint(x: 30, y: 52))
        path.addCurve(to: CGPoint(x: 66, y: 50), control1: CGPoint(x: 50, y: 10), control2: CGPoint(x: 56, y: 60))
        path.addCurve(to: CGPoint(x: 88, y: 24), control1: CGPoint(x: 74, y: 42), control2: CGPoint(x: 78, y: 18))
        path.addCurve(to: CGPoint(x: 108, y: 46), control1: CGPoint(x: 98, y: 30), control2: CGPoint(x: 100, y: 56))
        return path
    }()
}
