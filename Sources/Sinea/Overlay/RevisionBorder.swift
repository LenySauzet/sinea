import SwiftUI

struct RevisionBorder: View {
    private static let turnsPerSecond = 0.5
    private static let length = 0.38
    private static let segments = 32
    private static let glowMargin: CGFloat = 10

    let cornerRadius: CGFloat
    var isActive = true

    var body: some View {
        TimelineView(.animation(paused: !isActive)) { context in
            let head = context.date.turnProgress(turnsPerSecond: Self.turnsPerSecond)
            Canvas { canvas, size in
                let bounds = CGRect(origin: .zero, size: size).insetBy(dx: Self.glowMargin + 0.75, dy: Self.glowMargin + 0.75)
                let radius = min(cornerRadius - 0.75, bounds.height / 2)
                let outline = Path(roundedRect: bounds, cornerRadius: max(radius, 0), style: .continuous)
                var glow = canvas
                glow.addFilter(.blur(radius: 5))
                glow.opacity = 0.7
                Self.drawComet(along: outline, head: head, lineWidth: 4, in: glow)
                Self.drawComet(along: outline, head: head, lineWidth: 1.25, in: canvas)
            }
            .padding(-Self.glowMargin)
        }
        .animation(Motion.reveal) { $0.opacity(isActive ? 1 : 0) }
        .allowsHitTesting(false)
    }

    private static func drawComet(along outline: Path, head: Double, lineWidth: CGFloat, in canvas: GraphicsContext) {
        let step = length / Double(segments)
        let style = StrokeStyle(lineWidth: lineWidth, lineCap: .butt)
        for index in 0..<segments {
            let progress = Double(index + 1) / Double(segments)
            let start = head - length + Double(index) * step
            let shading = GraphicsContext.Shading.color(color(at: progress).opacity(intensity(at: progress)))
            for piece in pieces(from: start, to: start + step) {
                canvas.stroke(outline.trimmedPath(from: piece.lowerBound, to: piece.upperBound), with: shading, style: style)
            }
        }
    }

    private static func pieces(from start: Double, to end: Double) -> [ClosedRange<Double>] {
        let lower = start - floor(start)
        let upper = lower + (end - start)
        return upper <= 1 ? [lower...upper] : [lower...1, 0...(upper - 1)]
    }

    private static func intensity(at progress: Double) -> Double {
        pow(progress, 1.6) * min(1, (1 - progress) * 10 + 0.25)
    }

    private static func color(at progress: Double) -> Color {
        progress < 0.5
            ? Palette.trailStart.mix(with: Palette.trailMiddle, by: progress * 2)
            : Palette.trailMiddle.mix(with: Palette.trailEnd, by: (progress - 0.5) * 2)
    }
}

extension Date {
    func turnProgress(turnsPerSecond: Double) -> Double {
        (timeIntervalSinceReferenceDate * turnsPerSecond).truncatingRemainder(dividingBy: 1)
    }
}
