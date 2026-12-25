import SwiftUI

nonisolated extension Motif {
    func drawWeave(in context: inout GraphicsContext, size: CGSize, mood: Mood) {
        let shading = Self.shading(mood, from: 0.3, to: 1, width: size.width)
        let bands = [
            (start: CGPoint(x: 0.3, y: 1.15), control: CGPoint(x: 0.62, y: 0.15), end: CGPoint(x: 1.08, y: 0.3), twist: 0.15),
            (start: CGPoint(x: 0.45, y: -0.2), control: CGPoint(x: 0.7, y: 1.05), end: CGPoint(x: 1.08, y: 0.55), twist: 0.6),
            (start: CGPoint(x: 0.55, y: 1.2), control: CGPoint(x: 0.85, y: 0.1), end: CGPoint(x: 1.05, y: -0.15), twist: 0.35),
        ]
        Self.glow(
            &context, at: CGPoint(x: size.width * 0.72, y: size.height * 0.5), radius: size.height * 0.7, color: Color(hex: mood.glow),
            opacity: 0.3)
        context.drawLayer { layer in
            for band in bands {
                let edges = Self.band(band.start, band.control, band.end, twist: band.twist, size: size)
                var outline = Self.polyline(edges.leading)
                outline.addLines(edges.trailing.reversed())
                outline.closeSubpath()
                layer.drawLayer { inner in
                    inner.addFilter(.blur(radius: 10))
                    inner.opacity = 0.35
                    inner.fill(outline, with: .color(Color(hex: mood.glow)))
                }
                layer.drawLayer { inner in
                    inner.opacity = 0.42
                    inner.fill(outline, with: shading)
                    inner.blendMode = .multiply
                    inner.fill(
                        outline,
                        with: .linearGradient(
                            Gradient(colors: [.white, .black.opacity(0.5), .white]), startPoint: .zero,
                            endPoint: CGPoint(x: 0, y: size.height)))
                }
                layer.drawLayer { inner in
                    inner.opacity = 0.3
                    for fraction in stride(from: 0.125, to: 1, by: 0.125) {
                        let line = zip(edges.leading, edges.trailing).map { leading, trailing in
                            CGPoint(
                                x: leading.x + (trailing.x - leading.x) * fraction, y: leading.y + (trailing.y - leading.y) * fraction)
                        }
                        inner.stroke(Self.polyline(line), with: .color(.white), style: StrokeStyle(lineWidth: 0.4))
                    }
                }
                for edge in [edges.leading, edges.trailing] {
                    layer.stroke(Self.polyline(edge), with: shading, style: StrokeStyle(lineWidth: 1.3))
                    layer.stroke(Self.polyline(edge), with: .color(.white.opacity(0.45)), style: StrokeStyle(lineWidth: 0.5))
                }
            }
            Self.fadeIn(&layer, size: size, from: 0.26, to: 0.6)
        }
    }

    private static func band(
        _ start: CGPoint, _ control: CGPoint, _ end: CGPoint, twist: Double, size: CGSize
    ) -> (leading: [CGPoint], trailing: [CGPoint]) {
        let steps = 90
        let width = size.height * 0.15
        var leading: [CGPoint] = []
        var trailing: [CGPoint] = []
        for step in 0...steps {
            let t = Double(step) / Double(steps)
            let point = CGPoint(
                x: size.width * ((1 - t) * (1 - t) * start.x + 2 * (1 - t) * t * control.x + t * t * end.x),
                y: size.height * ((1 - t) * (1 - t) * start.y + 2 * (1 - t) * t * control.y + t * t * end.y))
            let tangent = CGPoint(
                x: size.width * (2 * (1 - t) * (control.x - start.x) + 2 * t * (end.x - control.x)),
                y: size.height * (2 * (1 - t) * (control.y - start.y) + 2 * t * (end.y - control.y)))
            let length = max(hypot(tangent.x, tangent.y), 0.001)
            let half = width * cos(2 * .pi * (t * 0.85 + twist))
            let normal = CGPoint(x: -tangent.y / length * half, y: tangent.x / length * half)
            leading.append(CGPoint(x: point.x + normal.x, y: point.y + normal.y))
            trailing.append(CGPoint(x: point.x - normal.x, y: point.y - normal.y))
        }
        return (leading, trailing)
    }
}
