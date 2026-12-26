import SwiftUI

struct StageSpotlight: View {
    private static let peak = 0.3
    private static let falloff = 4.0
    private static let stops = 16

    var body: some View {
        Canvas { context, size in
            let height = size.height
            let center = CGPoint(x: size.width / 2, y: height * 1.32)
            let radius = height * 1.12
            let stretch = 1.6
            var glow = context
            glow.translateBy(x: center.x, y: center.y)
            glow.scaleBy(x: stretch, y: 1)
            glow.fill(
                Path(ellipseIn: CGRect(x: -radius, y: -radius, width: radius * 2, height: radius * 2)),
                with: .radialGradient(Self.gradient(Palette.Violet.v600, peak: Self.peak), center: .zero, startRadius: 0, endRadius: radius)
            )
            glow.fill(
                Path(ellipseIn: CGRect(x: -radius * 0.6, y: -radius * 0.6, width: radius * 1.2, height: radius * 1.2)),
                with: .radialGradient(
                    Self.gradient(Palette.Violet.v300, peak: Self.peak * 0.32), center: .zero, startRadius: 0, endRadius: radius * 0.6))
            context.drawLayer { beam in
                beam.addFilter(.blur(radius: height * 0.12))
                var cone = Path()
                cone.move(to: CGPoint(x: size.width / 2 - height * 0.22, y: height * 1.05))
                cone.addLine(to: CGPoint(x: size.width / 2 + height * 0.22, y: height * 1.05))
                cone.addLine(to: CGPoint(x: size.width / 2 + height * 0.62, y: -height * 0.1))
                cone.addLine(to: CGPoint(x: size.width / 2 - height * 0.62, y: -height * 0.1))
                cone.closeSubpath()
                beam.fill(
                    cone,
                    with: .linearGradient(
                        Gradient(stops: [
                            .init(color: Palette.Violet.v500.opacity(0.07), location: 0),
                            .init(color: Palette.Violet.v500.opacity(0.025), location: 0.5),
                            .init(color: Palette.Violet.v500.opacity(0), location: 1),
                        ]), startPoint: CGPoint(x: 0, y: height), endPoint: CGPoint(x: 0, y: 0)))
            }
            if let grain = FilmGrain.tile {
                let tile = Image(decorative: grain, scale: 2)
                let side = CGFloat(FilmGrain.tileSize) / 2
                var grainy = context
                grainy.opacity = 0.18
                for x in stride(from: 0, to: size.width, by: side) {
                    for y in stride(from: 0, to: size.height, by: side) {
                        grainy.draw(tile, in: CGRect(x: x, y: y, width: side, height: side))
                    }
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private static func gradient(_ color: Color, peak: Double) -> Gradient {
        let floor = exp(-falloff)
        return Gradient(
            stops: (0...stops).map { index in
                let location = Double(index) / Double(stops)
                let strength = (exp(-falloff * location * location) - floor) / (1 - floor)
                return .init(color: color.opacity(peak * strength), location: location)
            })
    }
}
