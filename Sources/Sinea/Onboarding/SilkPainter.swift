import SwiftUI

nonisolated struct SilkPainter {
    private typealias Curve = [CGPoint]

    private static let upperRim: [Curve] = [
        [CGPoint(x: 0.9, y: -0.2), CGPoint(x: 0.7, y: 0.09), CGPoint(x: 0.5, y: 0.2), CGPoint(x: 0.34, y: 0.29)],
        [CGPoint(x: 0.34, y: 0.29), CGPoint(x: 0.22, y: 0.36), CGPoint(x: 0.12, y: 0.45), CGPoint(x: 0.14, y: 0.55)],
    ]
    private static let fold: [Curve] = [
        [CGPoint(x: 0.14, y: 0.55), CGPoint(x: 0.15, y: 0.66), CGPoint(x: 0.3, y: 0.76), CGPoint(x: 0.44, y: 0.81)],
        [CGPoint(x: 0.44, y: 0.81), CGPoint(x: 0.49, y: 0.825), CGPoint(x: 0.53, y: 0.835), CGPoint(x: 0.56, y: 0.84)],
    ]
    private static let diagonal: [Curve] = [
        [CGPoint(x: 0.56, y: 0.84), CGPoint(x: 0.72, y: 0.77), CGPoint(x: 0.9, y: 0.6), CGPoint(x: 1.06, y: 0.43)]
    ]
    private static let leftCrest: [Curve] = [
        [CGPoint(x: -0.06, y: 1.0), CGPoint(x: 0.15, y: 0.92), CGPoint(x: 0.38, y: 0.855), CGPoint(x: 0.56, y: 0.84)]
    ]
    private static let rightCrest: [Curve] = [
        [CGPoint(x: 0.52, y: 0.848), CGPoint(x: 0.68, y: 0.79), CGPoint(x: 0.88, y: 0.77), CGPoint(x: 1.06, y: 0.77)]
    ]
    private static let seam: [Curve] = [
        [CGPoint(x: 0.52, y: 0.848), CGPoint(x: 0.42, y: 0.88), CGPoint(x: 0.3, y: 0.97), CGPoint(x: 0.24, y: 1.06)]
    ]
    static let crossing = CGPoint(x: 0.555, y: 0.842)

    let size: CGSize
    let bleed: CGFloat

    func paint(_ layer: SilkLayer, in context: inout GraphicsContext) {
        switch layer {
        case .void: paintVoid(in: &context)
        case .back: paintBack(in: &context)
        case .front: paintFront(in: &context)
        case .glow: paintGlow(in: &context)
        }
    }

    private var width: CGFloat { size.width - 2 * bleed }
    private var height: CGFloat { size.height - 2 * bleed }

    private func point(_ unit: CGPoint) -> CGPoint {
        CGPoint(x: bleed + unit.x * width, y: bleed + unit.y * height)
    }

    private func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
        point(CGPoint(x: x, y: y))
    }

    private func append(_ curves: [Curve], to path: inout Path, reversed: Bool = false) {
        let ordered = reversed ? curves.reversed().map { Array($0.reversed()) } : curves
        for curve in ordered {
            if path.isEmpty { path.move(to: point(curve[0])) } else { path.addLine(to: point(curve[0])) }
            path.addCurve(to: point(curve[3]), control1: point(curve[1]), control2: point(curve[2]))
        }
    }

    private func stroke(_ curves: [Curve]) -> Path {
        var path = Path()
        append(curves, to: &path)
        return path
    }

    private var backSheet: Path {
        var path = Path()
        append(Self.upperRim + Self.fold + Self.diagonal, to: &path)
        path.addLine(to: point(1.1, -0.2))
        path.closeSubpath()
        return path
    }

    private var leftSheet: Path {
        var path = Path()
        append(Self.leftCrest, to: &path)
        path.addLine(to: point(0.72, 0.85))
        path.addLine(to: point(0.72, 1.06))
        path.addLine(to: point(-0.06, 1.06))
        path.closeSubpath()
        return path
    }

    private var rightSheet: Path {
        var path = Path()
        append(Self.rightCrest, to: &path)
        path.addLine(to: point(1.06, 1.06))
        append(Self.seam, to: &path, reversed: true)
        path.closeSubpath()
        return path
    }

    private func along(_ stops: [(Color, CGFloat)], from start: CGPoint, to end: CGPoint) -> GraphicsContext.Shading {
        .linearGradient(
            Gradient(stops: stops.map { Gradient.Stop(color: $0.0, location: $0.1) }), startPoint: point(start), endPoint: point(end))
    }

    private func paintVoid(in context: inout GraphicsContext) {
        let bounds = Path(CGRect(origin: .zero, size: size))
        context.fill(bounds, with: .color(Palette.Silk.void))
        context.fill(
            bounds,
            with: .radialGradient(
                Gradient(colors: [Palette.Silk.haze, Palette.Silk.haze.opacity(0)]), center: point(0.66, 0.36), startRadius: 0,
                endRadius: width * 0.7))
    }

    private func glow(
        _ path: Path, in context: inout GraphicsContext, shading: GraphicsContext.Shading, width lineWidth: CGFloat, blur: CGFloat,
        clip: Path? = nil, opacity: Double = 1
    ) {
        context.drawLayer { layer in
            if let clip { layer.clip(to: clip) }
            layer.opacity = opacity
            layer.addFilter(.blur(radius: blur))
            layer.stroke(path, with: shading, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round))
        }
    }

    private func rim(_ path: Path, in context: inout GraphicsContext, shading: GraphicsContext.Shading, width lineWidth: CGFloat) {
        glow(path, in: &context, shading: shading, width: 10, blur: 10, opacity: 0.7)
        glow(path, in: &context, shading: shading, width: 3, blur: 2.5, opacity: 0.8)
        context.stroke(path, with: shading, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
    }

    private func paintBack(in context: inout GraphicsContext) {
        let sheet = backSheet
        let upper = stroke(Self.upperRim)
        let fold = stroke(Self.fold)
        let diagonal = stroke(Self.diagonal)
        context.drawLayer { layer in
            layer.addFilter(.blur(radius: 3))
            layer.fill(
                sheet,
                with: along(
                    [(Palette.Silk.body.opacity(0.6), 0), (Palette.Silk.deep, 0.4), (Palette.Silk.deep.opacity(0.9), 1)],
                    from: CGPoint(x: 0.6, y: 0.02), to: CGPoint(x: 0.5, y: 0.6)))
        }
        let upperLight = along(
            [(Palette.Silk.lit, 0), (Palette.Silk.lit.opacity(0.6), 0.45), (Palette.Silk.lit.opacity(0), 1)],
            from: CGPoint(x: 0.7, y: 0), to: CGPoint(x: 0.15, y: 0.5))
        let diagonalLight = along(
            [(Palette.Silk.lavender, 0), (Palette.Silk.lit, 0.3), (Palette.Silk.lit.opacity(0.5), 1)],
            from: CGPoint(x: 0.56, y: 0.84), to: CGPoint(x: 1.04, y: 0.45))
        glow(upper, in: &context, shading: upperLight, width: 90, blur: 40, clip: sheet, opacity: 0.75)
        glow(diagonal, in: &context, shading: diagonalLight, width: 80, blur: 36, clip: sheet, opacity: 0.7)
        glow(fold, in: &context, shading: .color(Palette.Silk.edge), width: 36, blur: 20, clip: sheet, opacity: 0.14)
        glow(
            fold, in: &context,
            shading: along(
                [
                    (Palette.Silk.edge.opacity(0), 0), (Palette.Silk.edge, 0.35), (Palette.Silk.edge, 0.7),
                    (Palette.Silk.edge.opacity(0), 1),
                ],
                from: CGPoint(x: 0.14, y: 0.55), to: CGPoint(x: 0.56, y: 0.84)), width: 1.2, blur: 1.5, opacity: 0.22)
        rim(
            upper, in: &context,
            shading: along(
                [(Palette.Silk.rim, 0), (Palette.Silk.lavender.opacity(0.8), 0.4), (Palette.Silk.edge.opacity(0), 1)],
                from: CGPoint(x: 0.76, y: 0), to: CGPoint(x: 0.15, y: 0.52)), width: 1.4)
        rim(
            diagonal, in: &context,
            shading: along(
                [
                    (Palette.Silk.rim.opacity(0), 0), (Palette.Silk.rim, 0.12), (Palette.Silk.lavender, 0.4),
                    (Palette.Silk.edge.opacity(0.85), 1),
                ],
                from: CGPoint(x: 0.56, y: 0.84), to: CGPoint(x: 1.04, y: 0.45)), width: 1.5)
    }

    private func paintFront(in context: inout GraphicsContext) {
        let left = leftSheet
        let right = rightSheet
        let leftCrest = stroke(Self.leftCrest)
        let rightCrest = stroke(Self.rightCrest)
        let seam = stroke(Self.seam)
        context.fill(
            left,
            with: along(
                [(Palette.Silk.lavender.opacity(0.9), 0), (Palette.Silk.lit, 0.3), (Palette.Silk.body, 0.75), (Palette.Silk.deep, 1)],
                from: CGPoint(x: 0.36, y: 0.86),
                to: CGPoint(x: 0.24, y: 1.08)))
        glow(
            leftCrest, in: &context,
            shading: along(
                [(Palette.Silk.lavender.opacity(0.35), 0), (Palette.Silk.lavender, 0.75), (Palette.Silk.rim, 1)],
                from: CGPoint(x: 0, y: 0.98), to: CGPoint(x: 0.56, y: 0.84)), width: 60, blur: 24, clip: left, opacity: 0.8)
        rim(
            leftCrest, in: &context,
            shading: along(
                [
                    (Palette.Silk.lit.opacity(0.4), 0), (Palette.Silk.lavender, 0.7), (Palette.Silk.rim, 0.88),
                    (Palette.Silk.rim.opacity(0), 1),
                ],
                from: CGPoint(x: 0, y: 0.98), to: CGPoint(x: 0.56, y: 0.84)), width: 1.6)
        context.drawLayer { layer in
            layer.addFilter(.shadow(color: .black.opacity(0.6), radius: 14, x: -6, y: 2))
            layer.fill(
                right,
                with: along(
                    [(Palette.Silk.lit, 0), (Palette.Silk.body, 0.18), (Palette.Silk.deep, 0.5), (Palette.Silk.void, 0.95)],
                    from: CGPoint(x: 0.7, y: 0.78), to: CGPoint(x: 0.84, y: 1.08)))
        }
        glow(
            rightCrest, in: &context,
            shading: along(
                [(Palette.Silk.rim, 0), (Palette.Silk.lavender, 0.3), (Palette.Silk.lavender.opacity(0.7), 1)],
                from: CGPoint(x: 0.52, y: 0.85), to: CGPoint(x: 1.04, y: 0.77)), width: 54, blur: 22, clip: right, opacity: 0.65)
        glow(
            seam, in: &context,
            shading: along(
                [(Palette.Silk.edge.opacity(0), 0), (Palette.Silk.edge, 0.35), (Palette.Silk.edge.opacity(0.6), 1)],
                from: CGPoint(x: 0.52, y: 0.848), to: CGPoint(x: 0.24, y: 1.06)), width: 16, blur: 9, clip: right, opacity: 0.3)
        rim(
            rightCrest, in: &context,
            shading: along(
                [
                    (Palette.Silk.rim.opacity(0), 0), (Palette.Silk.rim, 0.12), (Palette.Silk.lavender, 0.4),
                    (Palette.Silk.lavender.opacity(0.7), 1),
                ],
                from: CGPoint(x: 0.52, y: 0.85), to: CGPoint(x: 1.04, y: 0.77)), width: 1.6)
        context.stroke(
            seam,
            with: along(
                [(Palette.Silk.edge.opacity(0), 0), (Palette.Silk.edge.opacity(0.65), 0.3), (Palette.Silk.edge.opacity(0.4), 1)],
                from: CGPoint(x: 0.52, y: 0.848), to: CGPoint(x: 0.24, y: 1.06)), style: StrokeStyle(lineWidth: 1, lineCap: .round))
    }

    private func paintGlow(in context: inout GraphicsContext) {
        let center = point(Self.crossing)
        let reach = width * 0.5
        let lights: [(Color, [(Double, Double)])] = [
            (Palette.Silk.lavender, [(0.3, 0.42), (0.4, 0.16)]),
            (Palette.Silk.rim, [(0.75, 0.05)]),
        ]
        context.drawLayer { layer in
            layer.addFilter(.blur(radius: 6))
            layer.translateBy(x: center.x, y: center.y)
            layer.scaleBy(x: 1, y: 0.42)
            let disc = Path(ellipseIn: CGRect(x: -reach, y: -reach, width: 2 * reach, height: 2 * reach))
            for (color, falloffs) in lights {
                let stops = stride(from: 0.0, through: 1.0, by: 1.0 / 32).map { distance in
                    let strength = falloffs.reduce(0) { $0 + $1.0 * exp(-pow(distance / $1.1, 2)) } * (1 - pow(distance, 6))
                    return Gradient.Stop(color: color.opacity(strength), location: distance)
                }
                layer.fill(disc, with: .radialGradient(Gradient(stops: stops), center: .zero, startRadius: 0, endRadius: reach))
            }
        }
    }
}
