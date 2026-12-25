import SwiftUI

nonisolated extension Motif {
    func drawHalo(in context: inout GraphicsContext, size: CGSize, mood: Mood) {
        let center = CGPoint(x: size.width * 0.78, y: size.height * 1.02)
        let ring = size.height * 0.62
        let colors = mood.ribbon.map { Color(hex: $0) }
        let angular = GraphicsContext.Shading.conicGradient(
            Gradient(colors: colors + [colors[0]]), center: center, angle: .degrees(180))
        Self.glow(&context, at: center, radius: ring * 1.9, color: Color(hex: mood.glow), opacity: 0.4)
        context.drawLayer { layer in
            for index in 0..<30 {
                let radius = ring * 1.12 + Double(index) * size.height * 0.07
                layer.opacity = 0.08 + 0.7 * pow(1 - Double(index) / 30, 1.6)
                layer.stroke(
                    Self.circle(center, radius), with: angular, style: StrokeStyle(lineWidth: index % 4 == 0 ? 1 : 0.55))
            }
            layer.opacity = 1
            Self.fadeIn(&layer, size: size, from: 0.25, to: 0.62)
        }
        context.drawLayer { layer in
            layer.addFilter(.blur(radius: 16))
            layer.opacity = 0.75
            layer.stroke(Self.circle(center, ring), with: angular, style: StrokeStyle(lineWidth: 18))
        }
        context.fill(
            Self.circle(center, ring),
            with: .radialGradient(
                Gradient(colors: [Color(hex: mood.mesh[0]), Color(hex: mood.mesh[0]).opacity(0.92)]), center: center, startRadius: 0,
                endRadius: ring))
        context.drawLayer { layer in
            layer.addFilter(.blur(radius: 2.5))
            layer.stroke(Self.circle(center, ring), with: .color(.white.opacity(0.7)), style: StrokeStyle(lineWidth: 2.5))
        }
        context.stroke(Self.circle(center, ring), with: angular, style: StrokeStyle(lineWidth: 1.4))
        context.stroke(Self.circle(center, ring - 0.8), with: .color(.white.opacity(0.55)), style: StrokeStyle(lineWidth: 0.6))
    }

    private static func circle(_ center: CGPoint, _ radius: Double) -> Path {
        Path(ellipseIn: CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2))
    }
}
