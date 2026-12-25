import SineaCore
import SwiftUI

nonisolated extension Motif {
    func drawSilk(in context: inout GraphicsContext, size: CGSize, mood: Mood, ribbons: Int) {
        var generator = SeededGenerator(seed: mood.seed &+ 11)
        let colors = mood.ribbon.map { Color(hex: $0) }
        let shading = Self.shading(mood, from: 0, to: 1, width: size.width)
        for blob in 0..<3 {
            let x = Double.random(in: 0.15..<0.95, using: &generator) * size.width
            let y = Double.random(in: 0.1..<0.9, using: &generator) * size.height
            let radius = Double.random(in: 0.25..<0.5, using: &generator) * size.height
            context.drawLayer { layer in
                layer.addFilter(.blur(radius: radius * 0.6))
                layer.opacity = 0.22 - Double(blob) * 0.06
                layer.fill(
                    Path(ellipseIn: CGRect(x: x - radius * 1.6, y: y - radius, width: radius * 3.2, height: radius * 2)),
                    with: .color(blob == 0 ? Color(hex: mood.glow) : colors[blob % colors.count]))
            }
        }
        let line = { (index: Int) in Self.silkLine(Double(index) / Double(ribbons - 1) * 2 - 1, size: size, mood: mood) }
        context.drawLayer { layer in
            layer.addFilter(.blur(radius: 18))
            layer.opacity = 0.4
            for index in stride(from: 0, to: ribbons, by: 5) {
                layer.stroke(line(index), with: shading, style: StrokeStyle(lineWidth: 7))
            }
        }
        context.drawLayer { layer in
            layer.addFilter(.blur(radius: 3.5))
            layer.opacity = 0.7
            for index in stride(from: 0, to: ribbons, by: 3) {
                layer.stroke(line(index), with: shading, style: StrokeStyle(lineWidth: 1.4))
            }
        }
        context.drawLayer { layer in
            layer.drawLayer { inner in
                inner.opacity = 0.34
                for index in 1..<(ribbons - 1) {
                    inner.stroke(line(index), with: shading, style: StrokeStyle(lineWidth: 0.6, lineCap: .round))
                }
            }
            layer.drawLayer { inner in
                inner.opacity = 0.95
                for edge in [0, ribbons - 1] {
                    inner.stroke(line(edge), with: shading, style: StrokeStyle(lineWidth: 1.2, lineCap: .round))
                }
            }
            layer.blendMode = .destinationIn
            layer.fill(
                Path(CGRect(origin: .zero, size: size)),
                with: .linearGradient(
                    Gradient(stops: [
                        .init(color: .clear, location: 0.15), .init(color: .white, location: 0.5), .init(color: .white, location: 0.68),
                        .init(color: .clear, location: 0.95),
                    ]), startPoint: .zero, endPoint: CGPoint(x: size.width, y: 0)))
        }
    }

    private static func silkLine(_ s: Double, size: CGSize, mood: Mood) -> Path {
        let steps = 60
        return polyline(
            (0...steps).map { step in
                let u = Double(step) / Double(steps)
                let center = size.height * (0.52 - mood.lift + 0.26 * sin(2 * .pi * (u * 0.9 + mood.sweep)) * (0.6 + 0.4 * u))
                let halfWidth = size.height * 0.2 * cos(2 * .pi * (u * 1.1 + mood.sweep * 0.5)) * (0.5 + 0.7 * u)
                return CGPoint(x: -0.05 * size.width + u * size.width * 1.1, y: center + halfWidth * s)
            })
    }
}
