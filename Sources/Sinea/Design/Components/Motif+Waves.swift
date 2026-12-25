import SwiftUI

nonisolated extension Motif {
    func drawWaves(in context: inout GraphicsContext, size: CGSize, mood: Mood) {
        let lines = 34
        let accent = 19
        let shading = Self.shading(mood, from: 0.25, to: 1, width: size.width)
        Self.glow(
            &context, at: CGPoint(x: size.width * 0.7, y: size.height * 0.55), radius: size.height * 0.65,
            color: Color(hex: mood.glow), opacity: 0.32)
        context.drawLayer { layer in
            layer.drawLayer { inner in
                inner.opacity = 0.5
                for index in 0..<lines where index != accent {
                    inner.stroke(
                        Self.wave(Double(index) / Double(lines - 1), size: size), with: shading,
                        style: StrokeStyle(lineWidth: index % 5 == 0 ? 0.9 : 0.55))
                }
            }
            let stroke = Self.wave(Double(accent) / Double(lines - 1), size: size)
            layer.drawLayer { inner in
                inner.addFilter(.blur(radius: 6))
                inner.stroke(stroke, with: .color(Color(hex: mood.glow)), style: StrokeStyle(lineWidth: 5))
            }
            layer.stroke(stroke, with: shading, style: StrokeStyle(lineWidth: 1.8))
            layer.stroke(stroke, with: .color(.white.opacity(0.55)), style: StrokeStyle(lineWidth: 0.6))
            Self.fadeIn(&layer, size: size, from: 0.18, to: 0.6)
        }
    }

    private static func wave(_ v: Double, size: CGSize) -> Path {
        let steps = 140
        return polyline(
            (0...steps).map { step in
                let u = Double(step) / Double(steps)
                let swell = u * u * (3 - 2 * u)
                let y =
                    size.height * (0.06 + 0.88 * v) + swell * size.height
                    * (0.17 * sin(2 * .pi * (u * 1.35 + v * 0.42)) + 0.07 * sin(2 * .pi * (u * 2.9 - v * 0.8)))
                return CGPoint(x: u * size.width, y: y)
            })
    }
}
