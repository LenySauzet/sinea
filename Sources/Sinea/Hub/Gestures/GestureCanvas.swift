import SwiftUI

nonisolated enum GestureCanvas {
    static let fingerTop = Color(hex: 0xFFFFFF)
    static let fingerRim = Color(hex: 0xE6E2FF)
    static let rippleRing = Color(hex: 0xB3A2FF)
    static let accent = Color(hex: 0x7357F6)

    static func draw(_ frame: GestureFrame, of choreography: GestureChoreography, in context: inout GraphicsContext) {
        let layout = choreography.layout
        let demo = choreography.demo
        if demo.keycaps.isEmpty {
            drawPad(layout.pad, in: &context)
        }
        if demo.showsKeyboard {
            drawKeyboard(layout, glow: frame.keyGlow, in: &context)
        }
        if frame.padPill > 0 {
            let pill = Path(roundedRect: choreography.pillRect, cornerRadius: choreography.pillRect.height / 2, style: .continuous)
            context.fill(pill, with: .color(Color(hex: 0x2A2A3A).opacity(frame.padPill)))
            context.stroke(pill, with: .color(.white.opacity(0.28 * frame.padPill)), lineWidth: 0.75)
        }
        drawKeycaps(demo.keycaps, press: frame.keycapPress, center: layout.center, in: &context)
        for guide in frame.guides where guide.count > 1 {
            drawGuide(guide, strength: frame.isResting ? 1 : 0.7, in: &context)
        }
        for trail in frame.trails {
            trail.draw(in: context)
        }
        if frame.isResting, demo.tracedWords.isEmpty {
            for guide in frame.guides where guide.count > 1 {
                drawArrowhead(from: guide[guide.count - 2], to: guide[guide.count - 1], in: &context)
            }
        }
        for ripple in frame.ripples where ripple.isVisible {
            drawRipple(ripple, in: &context)
        }
        for tick in frame.ticks {
            let ring = Path(ellipseIn: CGRect(x: tick.x - 3.5, y: tick.y - 3.5, width: 7, height: 7))
            context.fill(ring, with: .color(Palette.trailEnd.opacity(0.35)))
            context.fill(Path(ellipseIn: CGRect(x: tick.x - 1.75, y: tick.y - 1.75, width: 3.5, height: 3.5)), with: .color(.white))
        }
        for finger in frame.fingers where finger.opacity > 0.01 {
            drawFinger(finger, in: &context)
        }
    }

    static func drawPad(_ pad: CGRect, in context: inout GraphicsContext) {
        let radius = TrackpadLayout.cornerRadius
        let shape = Path(roundedRect: pad, cornerRadius: radius, style: .continuous)
        context.drawLayer { shadow in
            shadow.addFilter(.shadow(color: .black.opacity(0.55), radius: 18, y: 12))
            shadow.fill(shape, with: .color(Color(hex: 0x14141B)))
        }
        context.fill(
            shape,
            with: .linearGradient(
                Gradient(colors: [Color(hex: 0x2A2A35), Color(hex: 0x1F1F28), Color(hex: 0x191920)]),
                startPoint: CGPoint(x: pad.midX, y: pad.minY), endPoint: CGPoint(x: pad.midX, y: pad.maxY)))
        context.drawLayer { sheen in
            sheen.clip(to: shape)
            sheen.fill(
                shape,
                with: .radialGradient(
                    Gradient(colors: [.white.opacity(0.07), .white.opacity(0)]),
                    center: CGPoint(x: pad.minX + pad.width * 0.3, y: pad.minY),
                    startRadius: 0, endRadius: pad.width * 0.75))
        }
        context.stroke(
            Path(roundedRect: pad.insetBy(dx: 0.75, dy: 0.75), cornerRadius: radius - 0.75, style: .continuous),
            with: .linearGradient(
                Gradient(stops: [
                    .init(color: .white.opacity(0.2), location: 0), .init(color: .white.opacity(0.05), location: 0.18),
                    .init(color: .white.opacity(0.02), location: 0.8), .init(color: .white.opacity(0.06), location: 1),
                ]), startPoint: CGPoint(x: pad.midX, y: pad.minY), endPoint: CGPoint(x: pad.midX, y: pad.maxY)), lineWidth: 1)
        context.stroke(shape, with: .color(.black.opacity(0.5)), lineWidth: 0.5)
    }

    static func drawGuide(_ guide: [CGPoint], strength: Double, in context: inout GraphicsContext) {
        var path = Path()
        path.addLines(guide)
        context.stroke(
            path,
            with: .linearGradient(
                Gradient(colors: [.white.opacity(0.03 * strength), .white.opacity(0.13 * strength)]), startPoint: guide[0],
                endPoint: guide[guide.count - 1]),
            style: StrokeStyle(lineWidth: 1, lineCap: .round, lineJoin: .round))
    }

    static func drawKeyboard(_ layout: TrackpadLayout, glow: [Character: Double], in context: inout GraphicsContext) {
        let size = layout.keySize
        for key in layout.keys {
            let lit = glow[key.letter] ?? 0
            let rect = CGRect(x: key.center.x - size / 2, y: key.center.y - size / 2, width: size, height: size)
            let shape = Path(roundedRect: rect, cornerRadius: 5, style: .continuous)
            context.fill(shape, with: .color(.white.opacity(0.04 * (1 - lit))))
            context.stroke(shape, with: .color(.white.opacity(0.05 * (1 - lit))), lineWidth: 0.5)
            if lit > 0 {
                context.drawLayer { glow in
                    glow.addFilter(.blur(radius: 6))
                    glow.opacity = 0.5 * lit
                    glow.fill(shape, with: .color(accent))
                }
                context.fill(shape, with: .color(accent.opacity(0.55 * lit)))
                context.stroke(shape, with: .color(.white.opacity(0.25 * lit)), lineWidth: 0.5)
            }
            context.draw(
                Text(String(key.letter).uppercased())
                    .font(.system(size: size * 0.4, weight: .medium))
                    .foregroundStyle(.white.opacity(0.28 + 0.67 * lit)),
                at: key.center)
        }
    }

    static func drawKeycaps(_ labels: [String], press: [Double], center: CGPoint, in context: inout GraphicsContext) {
        guard !labels.isEmpty else { return }
        let widths: [CGFloat] = labels.map { $0.count > 1 ? 116 : 62 }
        let height: CGFloat = 56
        let gap: CGFloat = 12
        var x = center.x - (widths.reduce(0, +) + gap * CGFloat(labels.count - 1)) / 2
        for (index, label) in labels.enumerated() {
            let pressed = index < press.count ? press[index] : 0
            let scale = 1 - 0.06 * pressed
            let width = widths[index] * scale
            let rect = CGRect(
                x: x + (widths[index] - width) / 2, y: center.y - height * scale / 2 + 2 * pressed, width: width, height: height * scale)
            let shape = Path(roundedRect: rect, cornerRadius: 11, style: .continuous)
            if pressed > 0 {
                context.drawLayer { layer in
                    layer.addFilter(.blur(radius: 14))
                    layer.opacity = 0.55 * pressed
                    layer.fill(shape, with: .color(accent))
                }
            }
            context.fill(
                Path(roundedRect: rect.offsetBy(dx: 0, dy: 3 * (1 - pressed)), cornerRadius: 11, style: .continuous),
                with: .color(.black.opacity(0.5)))
            context.fill(
                shape,
                with: .linearGradient(
                    Gradient(colors: [Color(hex: 0x262634), Color(hex: 0x1C1C28)]), startPoint: CGPoint(x: rect.midX, y: rect.minY),
                    endPoint: CGPoint(x: rect.midX, y: rect.maxY)))
            context.fill(shape, with: .color(accent.opacity(pressed)))
            context.stroke(shape, with: .color(.white.opacity(0.1 + 0.15 * pressed)), lineWidth: 0.75)
            context.draw(
                Text(label).font(.system(size: label.count > 1 ? 15 : 19, weight: .medium)).foregroundStyle(
                    .white.opacity(0.6 + 0.4 * pressed)),
                at: CGPoint(x: rect.midX, y: rect.midY))
            x += widths[index] + gap
        }
    }

    static func drawRipple(_ ripple: Ripple, in context: inout GraphicsContext) {
        let center = ripple.center
        let glow = ripple.glowRadius
        context.fill(
            Path(ellipseIn: CGRect(x: center.x - glow, y: center.y - glow, width: glow * 2, height: glow * 2)),
            with: .radialGradient(
                Gradient(colors: [accent.opacity(ripple.glowOpacity), accent.opacity(0)]), center: center, startRadius: 0, endRadius: glow))
        let ring = ripple.ringRadius
        context.stroke(
            Path(ellipseIn: CGRect(x: center.x - ring, y: center.y - ring, width: ring * 2, height: ring * 2)),
            with: .color(rippleRing.opacity(ripple.ringOpacity)), lineWidth: ripple.ringWidth)
    }

    static func drawFinger(_ finger: Finger, in context: inout GraphicsContext) {
        let radius = Finger.diameter / 2 * finger.scale
        let p = finger.position
        let rect = CGRect(x: p.x - radius, y: p.y - radius, width: radius * 2, height: radius * 2)
        if finger.halo > 0 {
            let halo = radius + 10 * finger.halo
            context.fill(
                Path(ellipseIn: CGRect(x: p.x - halo, y: p.y - halo, width: halo * 2, height: halo * 2)),
                with: .radialGradient(
                    Gradient(colors: [accent.opacity(0.55 * finger.halo * finger.opacity), accent.opacity(0)]), center: p,
                    startRadius: radius * 0.6, endRadius: halo))
        }
        var light = context
        light.blendMode = .plusLighter
        let bloom = radius + 9 + 8 * finger.glow
        light.fill(
            Path(ellipseIn: CGRect(x: p.x - bloom, y: p.y - bloom, width: bloom * 2, height: bloom * 2)),
            with: .radialGradient(
                Gradient(colors: [
                    Palette.trailMiddle.opacity((0.22 + 0.4 * finger.glow) * finger.opacity), Palette.trailStart.opacity(0),
                ]), center: p, startRadius: radius * 0.7, endRadius: bloom))
        context.drawLayer { layer in
            layer.opacity = finger.opacity
            layer.addFilter(.shadow(color: Color(hex: 0x0A0820).opacity(0.6), radius: 5, y: 2.5))
            layer.fill(
                Path(ellipseIn: rect),
                with: .radialGradient(
                    Gradient(stops: [
                        .init(color: fingerTop, location: 0), .init(color: Color(hex: 0xF6F4FF), location: 0.55),
                        .init(color: fingerRim, location: 1),
                    ]), center: CGPoint(x: p.x - radius * 0.25, y: p.y - radius * 0.3), startRadius: 0, endRadius: radius * 1.3))
        }
        context.stroke(
            Path(ellipseIn: rect.insetBy(dx: 0.5, dy: 0.5)),
            with: .linearGradient(
                Gradient(colors: [.white.opacity(0.9 * finger.opacity), fingerRim.opacity(0.4 * finger.opacity)]),
                startPoint: CGPoint(x: p.x, y: rect.minY), endPoint: CGPoint(x: p.x, y: rect.maxY)), lineWidth: 1)
    }

    static func drawArrowhead(from start: CGPoint, to end: CGPoint, in context: inout GraphicsContext) {
        let angle = atan2(end.y - start.y, end.x - start.x)
        let size: CGFloat = 6
        var path = Path()
        path.move(to: CGPoint(x: end.x - size * cos(angle - 0.6), y: end.y - size * sin(angle - 0.6)))
        path.addLine(to: end)
        path.addLine(to: CGPoint(x: end.x - size * cos(angle + 0.6), y: end.y - size * sin(angle + 0.6)))
        context.stroke(
            path, with: .color(Palette.trailEnd.opacity(0.7)), style: StrokeStyle(lineWidth: 1.4, lineCap: .round, lineJoin: .round))
    }
}
