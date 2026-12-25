import SwiftUI

nonisolated enum Motif: Sendable {
    case silk
    case loops
    case halo
    case weave
    case waves
    case dune

    func draw(in context: inout GraphicsContext, size: CGSize, mood: Mood, ribbons: Int) {
        switch self {
        case .silk: drawSilk(in: &context, size: size, mood: mood, ribbons: ribbons)
        case .loops: drawLoops(in: &context, size: size, mood: mood)
        case .halo: drawHalo(in: &context, size: size, mood: mood)
        case .weave: drawWeave(in: &context, size: size, mood: mood)
        case .waves: drawWaves(in: &context, size: size, mood: mood)
        case .dune: drawDune(in: &context, size: size, mood: mood)
        }
        context.fill(
            Path(CGRect(origin: .zero, size: size)),
            with: .radialGradient(
                Gradient(colors: [.clear, .black.opacity(0.55)]), center: CGPoint(x: size.width * 0.55, y: size.height * 0.5),
                startRadius: size.height * 0.3, endRadius: max(size.width, size.height) * 0.75))
    }

    static func polyline(_ points: some Collection<CGPoint>) -> Path {
        var path = Path()
        path.addLines(Array(points))
        return path
    }

    static func shading(_ mood: Mood, from start: Double, to end: Double, width: Double) -> GraphicsContext.Shading {
        .linearGradient(
            Gradient(colors: mood.ribbon.map { Color(hex: $0) }), startPoint: CGPoint(x: start * width, y: 0),
            endPoint: CGPoint(x: end * width, y: 0))
    }

    static func fadeIn(_ layer: inout GraphicsContext, size: CGSize, from start: Double, to end: Double) {
        layer.blendMode = .destinationIn
        layer.fill(
            Path(CGRect(origin: .zero, size: size)),
            with: .linearGradient(
                Gradient(stops: [.init(color: .clear, location: start), .init(color: .white, location: end)]), startPoint: .zero,
                endPoint: CGPoint(x: size.width, y: 0)))
    }

    static func glow(_ context: inout GraphicsContext, at center: CGPoint, radius: Double, color: Color, opacity: Double) {
        context.drawLayer { layer in
            layer.addFilter(.blur(radius: radius * 0.5))
            layer.opacity = opacity
            layer.fill(
                Path(ellipseIn: CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)),
                with: .color(color))
        }
    }
}
