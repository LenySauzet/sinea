import SwiftUI

nonisolated enum GestureCanvas {
    static let fingerTop = Color(hex: 0xFFFFFF)
    static let fingerRim = Color(hex: 0xE6E2FF)
    static let rippleRing = Color(hex: 0xB3A2FF)
    static let accent = Color(hex: 0x7357F6)
    static let fingerPressed = Color(hex: 0x4A3F86)

    static func drawTouches(_ frame: GestureFrame, of choreography: GestureChoreography, in context: inout GraphicsContext) {
        let layout = choreography.layout
        let demo = choreography.demo
        if demo.keycaps.isEmpty {
            drawPad(layout.pad, in: &context)
        }
        drawKeycaps(demo.keycaps, press: frame.keycapPress, center: layout.padCenter, in: &context)
        if frame.isResting || !demo.tracedWords.isEmpty {
            for guide in frame.guides where guide.count > 1 {
                drawGuide(guide, strength: frame.isResting ? 1 : 0.7, in: &context)
            }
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
        for finger in frame.fingers where finger.opacity > 0.01 {
            drawFinger(finger, in: &context)
        }
    }

    static func drawScreen(_ frame: GestureFrame, in context: inout GraphicsContext) {
        for trail in frame.screenTrails {
            trail.draw(in: context)
        }
        for ripple in frame.screenRipples where ripple.isVisible {
            drawRipple(ripple, in: &context)
        }
        if let pointer = frame.pointer {
            drawPointer(pointer, in: &context)
        }
    }

    static func drawPointer(_ pointer: Pointer, in context: inout GraphicsContext) {
        guard pointer.opacity > 0.01 else { return }
        let tip = pointer.position
        let scale = 1 - 0.14 * pointer.press
        let outline: [CGPoint] = [
            CGPoint(x: 0, y: 0), CGPoint(x: 0, y: 15), CGPoint(x: 3.6, y: 11.6), CGPoint(x: 6.2, y: 17.2), CGPoint(x: 8.6, y: 16.2),
            CGPoint(x: 6.1, y: 10.7), CGPoint(x: 10.8, y: 10.7),
        ]
        var arrow = Path()
        arrow.addLines(outline.map { CGPoint(x: tip.x + $0.x * scale, y: tip.y + $0.y * scale) })
        arrow.closeSubpath()
        context.drawLayer { layer in
            layer.opacity = pointer.opacity
            layer.addFilter(.shadow(color: .black.opacity(0.5), radius: 2 - pointer.press, y: 1 - 0.6 * pointer.press))
            layer.fill(arrow, with: .color(.black))
            layer.stroke(arrow, with: .color(.white), style: StrokeStyle(lineWidth: 1.1, lineJoin: .round))
        }
    }

    static func drawPad(_ pad: CGRect, in context: inout GraphicsContext) {
        let radius = StageLayout.padCornerRadius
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
        let radius = Finger.diameter / 2 * finger.scale * (1 - 0.12 * finger.press)
        let p = finger.position
        let rect = CGRect(x: p.x - radius, y: p.y - radius, width: radius * 2, height: radius * 2)
        if finger.press > 0 {
            let well = radius + 9
            context.fill(
                Path(ellipseIn: CGRect(x: p.x - well, y: p.y - well, width: well * 2, height: well * 2)),
                with: .radialGradient(
                    Gradient(colors: [.black.opacity(0.55 * finger.press * finger.opacity), .black.opacity(0)]), center: p,
                    startRadius: radius * 0.7, endRadius: well))
        }
        if finger.hold > 0 {
            drawHold(finger, radius: radius, in: &context)
        }
        var light = context
        light.blendMode = .plusLighter
        let bloom = radius + 9 + 8 * finger.glow
        light.fill(
            Path(ellipseIn: CGRect(x: p.x - bloom, y: p.y - bloom, width: bloom * 2, height: bloom * 2)),
            with: .radialGradient(
                Gradient(colors: [
                    Palette.trailMiddle.opacity((0.22 + 0.4 * finger.glow) * (1 - 0.7 * finger.press) * finger.opacity),
                    Palette.trailStart.opacity(0),
                ]), center: p, startRadius: radius * 0.7, endRadius: bloom))
        context.drawLayer { layer in
            layer.opacity = finger.opacity
            layer.addFilter(.shadow(color: Color(hex: 0x0A0820).opacity(0.6), radius: 5 - 3.5 * finger.press, y: 2.5 - 2 * finger.press))
            layer.fill(
                Path(ellipseIn: rect),
                with: .radialGradient(
                    Gradient(stops: [
                        .init(color: fingerTop, location: 0), .init(color: Color(hex: 0xF6F4FF), location: 0.55),
                        .init(color: fingerRim, location: 1),
                    ]), center: CGPoint(x: p.x - radius * 0.25, y: p.y - radius * 0.3), startRadius: 0, endRadius: radius * 1.3))
            layer.fill(Path(ellipseIn: rect), with: .color(fingerPressed.opacity(0.32 * finger.press)))
        }
        context.stroke(
            Path(ellipseIn: rect.insetBy(dx: 0.5, dy: 0.5)),
            with: .linearGradient(
                Gradient(colors: [.white.opacity(0.9 * finger.opacity), fingerRim.opacity(0.4 * finger.opacity)]),
                startPoint: CGPoint(x: p.x, y: rect.minY), endPoint: CGPoint(x: p.x, y: rect.maxY)), lineWidth: 1)
    }

    static func drawHold(_ finger: Finger, radius: CGFloat, in context: inout GraphicsContext) {
        let p = finger.position
        let strength = finger.hold * finger.opacity
        let halo = radius + 12
        context.fill(
            Path(ellipseIn: CGRect(x: p.x - halo, y: p.y - halo, width: halo * 2, height: halo * 2)),
            with: .radialGradient(
                Gradient(colors: [accent.opacity(0.5 * strength * finger.charge), accent.opacity(0)]), center: p,
                startRadius: radius * 0.6, endRadius: halo))
        let ring = radius + 5
        context.stroke(
            Path(ellipseIn: CGRect(x: p.x - ring, y: p.y - ring, width: ring * 2, height: ring * 2)),
            with: .color(.white.opacity(0.12 * strength)), lineWidth: 1.5)
        var arc = Path()
        arc.addArc(
            center: p, radius: ring, startAngle: .degrees(-90), endAngle: .degrees(-90 + 360 * finger.charge), clockwise: false)
        context.stroke(arc, with: .color(rippleRing.opacity(0.95 * strength)), style: StrokeStyle(lineWidth: 2, lineCap: .round))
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
