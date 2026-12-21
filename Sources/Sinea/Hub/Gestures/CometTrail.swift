import SwiftUI

nonisolated struct CometTrail: Equatable, Sendable {
    static let fullLength: CGFloat = 36

    var points: [CGPoint]
    var width: CGFloat = 15
    var glowWidth: CGFloat = 22
    var opacity = 1.0

    static func sampling(
        window: Double, at time: Double, since start: Double, width: CGFloat = 15, glowWidth: CGFloat = 22, opacity: Double = 1,
        samples: Int = 40, position: (Double) -> CGPoint
    ) -> CometTrail? {
        let from = max(time - window, start)
        guard time > from else { return nil }
        let points = (0...samples).map { position(from + (time - from) * Double($0) / Double(samples)) }
        return CometTrail(points: points, width: width, glowWidth: glowWidth, opacity: opacity)
    }

    var head: CGPoint { points.last ?? .zero }

    var length: CGFloat {
        zip(points, points.dropFirst()).reduce(0) { $0 + hypot($1.1.x - $1.0.x, $1.1.y - $1.0.y) }
    }

    var intensity: Double {
        Double(min(length / Self.fullLength, 1))
    }

    func widths(maximum: CGFloat) -> [CGFloat] {
        let total = max(length, 0.0001)
        var travelled: CGFloat = 0
        var widths: [CGFloat] = []
        for (index, point) in points.enumerated() {
            if index > 0 { travelled += hypot(point.x - points[index - 1].x, point.y - points[index - 1].y) }
            widths.append(maximum * CGFloat(intensity) * pow(travelled / total, 0.8))
        }
        return widths
    }

    func outline(maximum: CGFloat) -> Path {
        let distinct = points.reduce(into: [CGPoint]()) { kept, point in
            if let last = kept.last, hypot(point.x - last.x, point.y - last.y) < 0.4 { return }
            kept.append(point)
        }
        guard distinct.count > 1 else { return Path() }
        let trail = CometTrail(points: distinct, width: width, glowWidth: glowWidth, opacity: opacity)
        let widths = trail.widths(maximum: maximum)
        var normals: [CGVector] = []
        for index in distinct.indices {
            let before = distinct[max(index - 1, 0)]
            let after = distinct[min(index + 1, distinct.count - 1)]
            let dx = after.x - before.x
            let dy = after.y - before.y
            let norm = max(hypot(dx, dy), 0.0001)
            normals.append(CGVector(dx: -dy / norm, dy: dx / norm))
        }
        var path = Path()
        let left = distinct.indices.map {
            CGPoint(x: distinct[$0].x + normals[$0].dx * widths[$0] / 2, y: distinct[$0].y + normals[$0].dy * widths[$0] / 2)
        }
        let right = distinct.indices.map {
            CGPoint(x: distinct[$0].x - normals[$0].dx * widths[$0] / 2, y: distinct[$0].y - normals[$0].dy * widths[$0] / 2)
        }
        path.addLines(left)
        let head = distinct[distinct.count - 1]
        let angle = atan2(normals[normals.count - 1].dy, normals[normals.count - 1].dx)
        path.addArc(
            center: head, radius: widths[widths.count - 1] / 2, startAngle: .radians(angle), endAngle: .radians(angle - .pi),
            clockwise: true)
        path.addLines(right.reversed())
        path.closeSubpath()
        return path
    }

    func draw(in context: GraphicsContext) {
        guard points.count > 1, length > 0.5, opacity > 0.01 else { return }
        let far = points.max { hypot($0.x - head.x, $0.y - head.y) < hypot($1.x - head.x, $1.y - head.y) } ?? points[0]
        let stops = Palette.trailStrokeStops.map { Color(.sRGB, red: $0.x, green: $0.y, blue: $0.z) }
        let gradient = Gradient(stops: [
            .init(color: stops[0].opacity(0), location: 0),
            .init(color: stops[0].opacity(0.55), location: 0.3),
            .init(color: stops[1].opacity(0.9), location: 0.7),
            .init(color: stops[2], location: 1),
        ])
        let highlight = Gradient(stops: [
            .init(color: .white.opacity(0), location: 0.35),
            .init(color: .white.opacity(0.85), location: 1),
        ])
        let shading = GraphicsContext.Shading.linearGradient(gradient, startPoint: far, endPoint: head)
        var light = context
        light.blendMode = .plusLighter
        light.drawLayer { layer in
            layer.drawLayer { glow in
                glow.addFilter(.blur(radius: 7))
                glow.opacity = 0.6 * opacity
                glow.fill(outline(maximum: glowWidth), with: shading)
            }
            layer.drawLayer { core in
                core.opacity = opacity
                core.fill(outline(maximum: width), with: shading)
                core.fill(
                    outline(maximum: width * 0.38),
                    with: .linearGradient(highlight, startPoint: far, endPoint: head))
            }
        }
    }
}
