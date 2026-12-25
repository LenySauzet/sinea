import SwiftUI

nonisolated extension Motif {
    func drawDune(in context: inout GraphicsContext, size: CGSize, mood: Mood) {
        let colors = mood.ribbon.map { Color(hex: $0) }
        let ground = Color(hex: mood.mesh[0])
        Self.glow(
            &context, at: CGPoint(x: size.width * 0.8, y: size.height * 0.28), radius: size.height * 0.75,
            color: Color(hex: mood.glow), opacity: 0.45)
        let ridges = [
            (base: 0.42, height: 0.2, phase: 0.1, blur: 5.0, light: 0.32),
            (base: 0.58, height: 0.24, phase: 0.45, blur: 2.0, light: 0.42),
            (base: 0.76, height: 0.22, phase: 0.8, blur: 0.0, light: 0.55),
        ]
        context.drawLayer { layer in
            for (index, ridge) in ridges.enumerated() {
                let crest = Self.crest(base: ridge.base, height: ridge.height, phase: ridge.phase, size: size)
                var body = Self.polyline(crest)
                body.addLine(to: CGPoint(x: size.width, y: size.height))
                body.addLine(to: CGPoint(x: 0, y: size.height))
                body.closeSubpath()
                let top = crest.map(\.y).min() ?? 0
                layer.drawLayer { inner in
                    if ridge.blur > 0 { inner.addFilter(.blur(radius: ridge.blur)) }
                    inner.fill(
                        body,
                        with: .linearGradient(
                            Gradient(colors: [colors[min(index + 1, colors.count - 1)].opacity(ridge.light), ground.opacity(0.96)]),
                            startPoint: CGPoint(x: 0, y: top), endPoint: CGPoint(x: 0, y: top + size.height * 0.32)))
                    inner.drawLayer { rim in
                        rim.addFilter(.blur(radius: 5))
                        rim.opacity = 0.7
                        rim.stroke(Self.polyline(crest), with: .color(colors[2]), style: StrokeStyle(lineWidth: 3))
                    }
                    inner.stroke(
                        Self.polyline(crest), with: Self.shading(mood, from: 0.3, to: 1, width: size.width),
                        style: StrokeStyle(lineWidth: 1.1))
                }
            }
            Self.fadeIn(&layer, size: size, from: 0.1, to: 0.55)
        }
    }

    private static func crest(base: Double, height: Double, phase: Double, size: CGSize) -> [CGPoint] {
        let steps = 120
        return (0...steps).map { step in
            let u = Double(step) / Double(steps)
            let swell = 0.5 + 0.5 * sin(2 * .pi * (u * 0.9 + phase))
            let ripple = 0.18 * sin(2 * .pi * (u * 2.3 + phase * 1.7))
            return CGPoint(x: u * size.width, y: size.height * (base - height * (pow(swell, 1.8) + ripple) * (0.4 + 0.6 * u)))
        }
    }
}
