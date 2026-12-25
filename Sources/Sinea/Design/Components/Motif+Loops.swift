import SwiftUI

nonisolated extension Motif {
    func drawLoops(in context: inout GraphicsContext, size: CGSize, mood: Mood) {
        let tube = min(size.height * 0.1, 24)
        let main = Self.loopPoints(
            size: size, origin: CGPoint(x: size.width - size.height * 1.25, y: size.height * 0.56), scale: 0.7, heading: -0.18)
        let echo = Self.loopPoints(
            size: size, origin: CGPoint(x: size.width - size.height * 0.4, y: size.height * 0.26), scale: 0.45, heading: -0.3)
        let shading = Self.shading(mood, from: 0.3, to: 1, width: size.width)
        Self.glow(
            &context, at: CGPoint(x: size.width * 0.74, y: size.height * 0.45), radius: size.height * 0.7, color: Color(hex: mood.glow),
            opacity: 0.3)
        context.drawLayer { layer in
            layer.drawLayer { inner in
                inner.addFilter(.blur(radius: 5))
                inner.opacity = 0.3
                inner.stroke(
                    Self.polyline(echo), with: shading, style: StrokeStyle(lineWidth: tube * 0.5, lineCap: .round, lineJoin: .round))
            }
            layer.drawLayer { inner in
                inner.addFilter(.blur(radius: tube * 1.2))
                inner.opacity = 0.5
                inner.stroke(Self.polyline(main), with: .color(Color(hex: mood.glow)), style: StrokeStyle(lineWidth: tube * 1.4))
            }
            Self.shadow(&layer, Self.polyline(main), tube: tube)
            Self.tube(&layer, Self.polyline(main), tube: tube, shading: shading)
            for crossing in Self.crossings(main, tube: tube) {
                let reach = tube * 2.2
                let lower = Self.exit(main, from: crossing.index, step: -1, beyond: reach + tube)
                let upper = Self.exit(main, from: crossing.index, step: 1, beyond: reach + tube)
                let over = Self.polyline(main[lower...upper])
                layer.drawLayer { inner in
                    Self.shadow(&inner, over, tube: tube)
                    Self.tube(&inner, over, tube: tube, shading: shading)
                    inner.blendMode = .destinationIn
                    inner.fill(
                        Path(CGRect(origin: .zero, size: size)),
                        with: .radialGradient(
                            Gradient(stops: [.init(color: .white, location: 0.55), .init(color: .clear, location: 1)]),
                            center: crossing.point, startRadius: 0, endRadius: reach))
                }
            }
            Self.fadeIn(&layer, size: size, from: 0.42, to: 0.78)
        }
    }

    private static func shadow(_ context: inout GraphicsContext, _ path: Path, tube: Double) {
        context.drawLayer { inner in
            inner.addFilter(.blur(radius: tube * 0.45))
            inner.opacity = 0.6
            inner.stroke(
                path.offsetBy(dx: 0, dy: tube * 0.35), with: .color(.black), style: StrokeStyle(lineWidth: tube, lineCap: .round))
        }
    }

    private static func tube(_ context: inout GraphicsContext, _ path: Path, tube: Double, shading: GraphicsContext.Shading) {
        let style = { (width: Double) in StrokeStyle(lineWidth: tube * width, lineCap: .round, lineJoin: .round) }
        context.stroke(path, with: .color(Color(hex: 0x05041A)), style: style(1))
        context.stroke(path, with: shading, style: style(0.84))
        context.stroke(path.offsetBy(dx: 0, dy: -tube * 0.1), with: .color(.white.opacity(0.14)), style: style(0.5))
        context.stroke(path.offsetBy(dx: 0, dy: -tube * 0.2), with: .color(.white.opacity(0.26)), style: style(0.22))
        context.stroke(path.offsetBy(dx: 0, dy: -tube * 0.22), with: .color(.white.opacity(0.7)), style: style(0.07))
    }

    private static func exit(_ points: [CGPoint], from index: Int, step: Int, beyond distance: Double) -> Int {
        var current = index
        let center = points[index]
        while current + step >= 0, current + step < points.count,
            hypot(points[current].x - center.x, points[current].y - center.y) < distance
        {
            current += step
        }
        return current
    }

    private static func crossings(_ points: [CGPoint], tube: Double) -> [(point: CGPoint, index: Int)] {
        var found: [(point: CGPoint, index: Int)] = []
        let gap = 40
        for later in stride(from: gap, to: points.count, by: 2) {
            for earlier in stride(from: 0, to: later - gap, by: 2)
            where hypot(points[later].x - points[earlier].x, points[later].y - points[earlier].y) < tube * 0.6 {
                if !found.contains(where: { hypot($0.point.x - points[later].x, $0.point.y - points[later].y) < tube * 2 }) {
                    found.append((points[later], later))
                }
                break
            }
        }
        return found
    }

    private static func loopPoints(size: CGSize, origin: CGPoint, scale: Double, heading: Double) -> [CGPoint] {
        let advance = 0.75
        let sway = 0.55
        let rise = 0.42
        let unit = size.height * scale
        let reach = (size.width / unit / advance + 2) * .pi
        let steps = 900
        let cosine = cos(heading)
        let sine = sin(heading)
        return (0...steps).map { index in
            let t = -reach + 2 * reach * Double(index) / Double(steps)
            let y = -rise * cos(t)
            let x = advance * t / .pi - sway * sin(t) - 0.12 * y
            return CGPoint(
                x: origin.x + (x * cosine - y * sine) * unit, y: origin.y + (x * sine + y * cosine) * unit)
        }
    }
}
