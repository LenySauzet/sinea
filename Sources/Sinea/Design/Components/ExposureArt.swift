import SineaCore
import SwiftUI

struct ExposureArt: View {
    let mood: Mood
    var ribbons = 46
    var drift = 0.0

    var body: some View {
        ZStack {
            MeshGradient(width: 3, height: 4, points: meshPoints, colors: mood.mesh.map { Color(hex: $0) }, smoothsColors: true)
            Canvas { context, size in drawRibbon(in: &context, size: size) }
            RadialGradient(colors: [.white.opacity(0.07), .clear], center: UnitPoint(x: 0.2, y: 0), startRadius: 0, endRadius: 500)
                .blendMode(.softLight)
            if let grain = FilmGrain.tile {
                Image(decorative: grain, scale: 2)
                    .resizable(resizingMode: .tile)
                    .blendMode(.overlay)
            }
        }
        .drawingGroup()
        .accessibilityHidden(true)
    }

    private var meshPoints: [SIMD2<Float>] {
        var generator = SeededGenerator(seed: mood.seed)
        var points: [SIMD2<Float>] = []
        for row in 0..<4 {
            for column in 0..<3 {
                let isEdgeX = column == 0 || column == 2
                let isEdgeY = row == 0 || row == 3
                let phase = Double(row * 3 + column)
                let jitterX =
                    isEdgeX ? 0 : Float.random(in: -0.18..<0.18, using: &generator) + Float(0.02 * sin(2 * .pi * (drift + phase / 7)))
                let jitterY =
                    isEdgeY ? 0 : Float.random(in: -0.08..<0.08, using: &generator) + Float(0.02 * cos(2 * .pi * (drift + phase / 5)))
                points.append(SIMD2(Float(column) / 2 + jitterX, Float(row) / 3 + jitterY))
            }
        }
        return points
    }

    private func center(_ u: Double, height: Double) -> Double {
        height * (0.52 - mood.lift + 0.26 * sin(2 * .pi * (u * 0.9 + mood.sweep)) * (0.6 + 0.4 * u))
    }

    private func halfWidth(_ u: Double, height: Double) -> Double {
        height * 0.2 * cos(2 * .pi * (u * 1.1 + mood.sweep * 0.5)) * (0.5 + 0.7 * u)
    }

    private func line(_ s: Double, size: CGSize) -> Path {
        var path = Path()
        let steps = 60
        for step in 0...steps {
            let u = Double(step) / Double(steps)
            let point = CGPoint(
                x: -0.05 * size.width + u * size.width * 1.1, y: center(u, height: size.height) + halfWidth(u, height: size.height) * s)
            if step == 0 { path.move(to: point) } else { path.addLine(to: point) }
        }
        return path
    }

    private func offset(_ index: Int) -> Double {
        Double(index) / Double(ribbons - 1) * 2 - 1
    }

    private func drawRibbon(in context: inout GraphicsContext, size: CGSize) {
        var generator = SeededGenerator(seed: mood.seed &+ 11)
        let colors = mood.ribbon.map { Color(hex: $0) }
        let shading = GraphicsContext.Shading.linearGradient(
            Gradient(colors: colors), startPoint: .zero, endPoint: CGPoint(x: size.width, y: 0))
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
        context.drawLayer { layer in
            layer.addFilter(.blur(radius: 18))
            layer.opacity = 0.4
            for index in stride(from: 0, to: ribbons, by: 5) {
                layer.stroke(line(offset(index), size: size), with: shading, style: StrokeStyle(lineWidth: 7))
            }
        }
        context.drawLayer { layer in
            layer.addFilter(.blur(radius: 3.5))
            layer.opacity = 0.7
            for index in stride(from: 0, to: ribbons, by: 3) {
                layer.stroke(line(offset(index), size: size), with: shading, style: StrokeStyle(lineWidth: 1.4))
            }
        }
        context.drawLayer { layer in
            layer.drawLayer { inner in
                inner.opacity = 0.34
                for index in 1..<(ribbons - 1) {
                    inner.stroke(line(offset(index), size: size), with: shading, style: StrokeStyle(lineWidth: 0.6, lineCap: .round))
                }
            }
            layer.drawLayer { inner in
                inner.opacity = 0.95
                for edge in [-1.0, 1.0] {
                    inner.stroke(line(edge, size: size), with: shading, style: StrokeStyle(lineWidth: 1.2, lineCap: .round))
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
        context.fill(
            Path(CGRect(origin: .zero, size: size)),
            with: .radialGradient(
                Gradient(colors: [.clear, .black.opacity(0.55)]), center: CGPoint(x: size.width * 0.55, y: size.height * 0.5),
                startRadius: size.height * 0.3, endRadius: max(size.width, size.height) * 0.75))
    }
}
