import SwiftUI

nonisolated struct GestureChoreography: Sendable {
    static let swipeWindow = 0.2
    static let traceWindow = 0.28
    static let stripFadeIn = 0.15
    static let stripFadeOut = 0.2
    static let fireTime = 0.72

    let demo: GestureDemo
    let layout: TrackpadLayout

    init(demo: GestureDemo, layout: TrackpadLayout? = nil) {
        self.demo = demo
        self.layout = layout ?? TrackpadLayout(stage: TrackpadLayout.stage, rows: demo.keyboardRows)
    }

    var loopDuration: Double { demo.loopDuration }

    func frame(at time: Double) -> GestureFrame {
        let t = time.truncatingRemainder(dividingBy: loopDuration)
        var frame = motion(at: t < 0 ? t + loopDuration : t)
        frame.progress = t / loopDuration
        return frame
    }

    func stripOpacity(at time: Double) -> Double {
        let t = time.truncatingRemainder(dividingBy: loopDuration)
        if t < Self.stripFadeIn { return Easing.segment(t, 0, Self.stripFadeIn) }
        return 1 - Easing.segment(t, loopDuration - Self.stripFadeOut, loopDuration)
    }

    var restingFrame: GestureFrame {
        var frame = motion(at: restingMoment)
        frame.trails = []
        frame.ripples = []
        frame.isFiring = false
        frame.isResting = true
        frame.fingers = frame.fingers.map { Finger(position: $0.position) }
        frame.effect = 1
        frame.unfold = demo.opensKeyboard && demo != .close ? 1 : 0
        frame.reveals = frame.reveals.map { _ in 1 }
        frame.caret = 1
        frame.keycapPress = frame.keycapPress.map { _ in 0 }
        frame.progress = 0
        if let path = tracePath {
            frame.trails = [CometTrail(points: path.resampled(count: 120), width: 5, glowWidth: 10, opacity: 0.4)]
            frame.keyGlow = Dictionary(tracedLetters.map { ($0, 0.35) }, uniquingKeysWith: max)
            frame.fingers = [Finger(position: path.point(at: 0))]
            frame.ticks = wordBoundaries.map { path.point(at: path.stops[$0]) }
        } else {
            frame.trails = frame.guides.map { CometTrail(points: $0, width: 5, glowWidth: 10, opacity: 0.4) }
        }
        return frame
    }

    private var restingMoment: Double {
        switch demo {
        case .typeKey, .otherReadings: 0.3
        case .deleteLetter, .deleteWord, .undo, .redo: demo.editCommand?.primaryMotion.isTap == true ? 0.3 : 0.2
        case .moveCursor: 0.4
        default: 0.2
        }
    }

    private func perform(_ motion: TrackpadMotion, at t: Double) -> GestureFrame {
        let c = layout.center
        let w = layout.pad.width
        switch motion {
        case .twoFingerTap, .twoFingerClick: return tap(count: 2, at: c, time: t)
        case .threeFingerTap, .threeFingerHold: return tap(count: 3, at: c, time: t)
        case .twoFingerSwipeLeft:
            return swipe(count: 2, from: CGPoint(x: c.x + w * 0.17, y: c.y), by: CGVector(dx: -w * 0.34, dy: 0), at: t)
        case .twoFingerSwipeRight:
            return swipe(count: 2, from: CGPoint(x: c.x - w * 0.17, y: c.y), by: CGVector(dx: w * 0.34, dy: 0), at: t)
        }
    }

    private func motion(at t: Double) -> GestureFrame {
        let c = layout.center
        let h = layout.pad.height
        let w = layout.pad.width
        switch demo {
        case .openAnywhere:
            var frame = swipe(count: 3, from: CGPoint(x: c.x, y: c.y - h * 0.25), by: CGVector(dx: 0, dy: h * 0.5), at: t)
            frame.unfold = unfold(at: t)
            return frame
        case .close:
            var frame = swipe(count: 2, from: CGPoint(x: c.x, y: c.y - h * 0.25), by: CGVector(dx: 0, dy: h * 0.5), at: t)
            frame.unfold = unfold(at: t)
            return frame
        case .send:
            return swipe(count: 2, from: CGPoint(x: c.x, y: c.y + h * 0.25), by: CGVector(dx: 0, dy: -h * 0.5), at: t)
        case .openFromPill:
            var frame = swipe(count: 2, from: CGPoint(x: c.x, y: pillRect.midY - 4), by: CGVector(dx: 0, dy: -h * 0.42), at: t)
            frame.padPill = 1 - 0.65 * frame.effect
            frame.unfold = unfold(at: t)
            return frame
        case .deleteLetter, .deleteWord, .undo, .redo:
            return perform(demo.editCommand?.primaryMotion ?? .twoFingerTap, at: t)
        case .moveCursor:
            return restThenMove(from: CGPoint(x: c.x - w * 0.2, y: c.y), by: w * 0.4, at: t)
        case .typeKey:
            let key = layout.keyCenter("e") ?? c
            return press(at: CGPoint(x: key.x + 4, y: key.y + layout.keySize * 0.55), clicks: [0.45], key: "e", time: t)
        case .otherReadings:
            return press(at: CGPoint(x: c.x, y: c.y + h * 0.05), clicks: [0.4, 0.62], key: nil, time: t)
        case .sendAsTraced:
            return keys(at: t)
        case .trace, .sentence:
            return trace(at: t)
        }
    }

    private func unfold(at t: Double) -> Double {
        let elapsed = max(t - Self.fireTime, 0)
        guard demo == .close else { return Motion.morphSpring.value(target: 1.0, time: elapsed) }
        return 1 - Motion.settleSpring.value(target: 1.0, time: elapsed)
    }

    var pillRect: CGRect {
        CGRect(x: layout.center.x - 28, y: layout.pad.maxY - 20, width: 56, height: 9)
    }

    private func offsets(_ count: Int, spacing: CGFloat = 30) -> [CGFloat] {
        (0..<count).map { (CGFloat($0) - CGFloat(count - 1) / 2) * spacing }
    }

    private func touchScale(_ t: Double, start: Double = 0) -> Double {
        1.18 - 0.18 * Easing.spring(elapsed: t - start, duration: 0.28, bounce: 0.18)
    }

    private func appearance(_ t: Double, start: Double = 0) -> Double {
        min(Easing.segment(t, start, start + 0.18) * 1.8, 1)
    }

    func swipe(count: Int, from origin: CGPoint, by delta: CGVector, at t: Double) -> GestureFrame {
        var frame = GestureFrame()
        let length = max(hypot(delta.dx, delta.dy), 0.0001)
        let direction = CGVector(dx: delta.dx / length, dy: delta.dy / length)
        let lift = Easing.easeIn(Easing.segment(t, 0.85, 1.05))
        for offset in offsets(count) {
            let base = CGPoint(x: origin.x - direction.dy * offset, y: origin.y + direction.dx * offset)
            let position = { (time: Double) -> CGPoint in
                let travel = CGFloat(Easing.flick(Easing.segment(time, 0.30, 0.85)))
                let anticipation = CGFloat(3 * Easing.bump(Easing.segment(time, 0.18, 0.32)))
                return CGPoint(
                    x: base.x + delta.dx * travel - direction.dx * anticipation, y: base.y + delta.dy * travel - direction.dy * anticipation
                )
            }
            var finger = Finger(position: position(t), scale: touchScale(t) * (1 - 0.18 * lift), opacity: appearance(t) * (1 - lift))
            if t > 0.30, t < 1.05,
                let trail = CometTrail.sampling(
                    window: Self.swipeWindow, at: t, since: 0.30, opacity: 1 - Easing.segment(t, 0.9, 1.05), position: position)
            {
                frame.trails.append(trail)
                finger.glow = trail.intensity * trail.opacity
            }
            frame.fingers.append(finger)
            frame.guides.append([base, CGPoint(x: base.x + delta.dx, y: base.y + delta.dy)])
            frame.ripples.append(Ripple(center: base, progress: Easing.segment(t, 0.04, 0.42)))
        }
        frame.isFiring = t > 0.70 && t < 0.95
        frame.effect = Easing.settle(Easing.segment(t, Self.fireTime, 1.20))
        return frame
    }

    func tap(count: Int, at center: CGPoint, time t: Double) -> GestureFrame {
        var frame = GestureFrame()
        let down = Easing.segment(t, 0.10, 0.16)
        let up = Easing.easeIn(Easing.segment(t, 0.24, 0.36))
        for offset in offsets(count) {
            let point = CGPoint(x: center.x + offset, y: center.y)
            frame.fingers.append(
                Finger(position: point, scale: (1.2 - 0.2 * Easing.settle(down)) * (1 - 0.12 * up), opacity: down * (1 - up)))
            frame.ripples.append(Ripple(center: point, progress: Easing.segment(t, 0.14, 0.56)))
            frame.ripples.append(Ripple(center: point, progress: Easing.segment(t, 0.24, 0.72), strength: 0.85))
            frame.guides.append([point])
        }
        frame.isFiring = t > 0.14 && t < 0.42
        frame.effect = Easing.settle(Easing.segment(t, 0.2, 0.6))
        return frame
    }

    func press(at point: CGPoint, clicks: [Double], key: Character?, time t: Double) -> GestureFrame {
        var frame = GestureFrame()
        let lift = Easing.easeIn(Easing.segment(t, 0.9, 1.05))
        let squeeze = clicks.map { Easing.bump(Easing.segment(t, $0, $0 + 0.14)) }.max() ?? 0
        frame.fingers = [
            Finger(
                position: point, scale: touchScale(t, start: 0.1) * (1 - 0.08 * squeeze) * (1 - 0.18 * lift),
                opacity: appearance(t, start: 0.1) * (1 - lift))
        ]
        frame.ripples = clicks.enumerated().map { index, start in
            Ripple(center: point, progress: Easing.segment(t, start, start + 0.42), strength: index == 0 ? 1 : 0.85)
        }
        frame.guides = [[point]]
        if let key {
            let lit = Easing.segment(t, clicks[0], clicks[0] + 0.06) * (1 - Easing.segment(t, clicks[0] + 0.3, clicks[0] + 0.6))
            frame.keyGlow = [key: max(lit, 0.0)]
        }
        let fired = clicks.last ?? 0
        frame.isFiring = t > fired && t < fired + 0.28
        frame.effect = Easing.settle(Easing.segment(t, fired + 0.06, fired + 0.5))
        return frame
    }

    func restThenMove(from origin: CGPoint, by distance: CGFloat, at t: Double) -> GestureFrame {
        var frame = GestureFrame()
        let lift = Easing.easeIn(Easing.segment(t, 1.5, 1.7))
        for offset in offsets(2) {
            let base = CGPoint(x: origin.x, y: origin.y + offset)
            let position = { (time: Double) -> CGPoint in
                CGPoint(x: base.x + distance * CGFloat(Easing.glide(Easing.segment(time, 0.6, 1.5))), y: base.y)
            }
            var finger = Finger(
                position: position(t), scale: touchScale(t) * (1 - 0.18 * lift), opacity: appearance(t) * (1 - lift),
                halo: Easing.bump(Easing.segment(t, 0.18, 0.6)))
            if t > 0.6, t < 1.7,
                let trail = CometTrail.sampling(
                    window: Self.swipeWindow, at: t, since: 0.6, opacity: 1 - Easing.segment(t, 1.55, 1.7), position: position)
            {
                frame.trails.append(trail)
                finger.glow = trail.intensity * trail.opacity
            }
            frame.fingers.append(finger)
            frame.guides.append([base, CGPoint(x: base.x + distance, y: base.y)])
            frame.ripples.append(Ripple(center: base, progress: Easing.segment(t, 0.04, 0.42)))
        }
        frame.caret = Easing.glide(Easing.segment(t, 0.6, 1.5))
        frame.effect = frame.caret
        return frame
    }

    func keys(at t: Double) -> GestureFrame {
        var frame = GestureFrame()
        let release = Easing.segment(t, 0.95, 1.07)
        frame.keycapPress = demo.keycaps.indices.map { index in
            let start = 0.4 + 0.18 * Double(index)
            return Easing.settle(Easing.segment(t, start, start + 0.12)) * (1 - release)
        }
        frame.isFiring = t > 0.58 && t < 0.95
        frame.effect = Easing.settle(Easing.segment(t, 0.72, 1.20))
        return frame
    }

    var tracePath: TracePath? {
        let anchors = tracedLetters.compactMap(layout.keyCenter)
        return anchors.count > 1 ? TracePath(through: anchors) : nil
    }

    var tracedLetters: [Character] {
        Array(demo.tracedWords.joined())
    }

    var wordBoundaries: [Int] {
        var boundaries: [Int] = []
        var index = -1
        for word in demo.tracedWords.dropLast() {
            index += word.count
            boundaries.append(index)
        }
        return boundaries
    }

    var travel: (start: Double, end: Double) {
        demo == .sentence ? (0.22, 3.2) : (0.22, 1.30)
    }

    func visitTime(ofLetter index: Int, on path: TracePath) -> Double {
        travel.start + (travel.end - travel.start) * Easing.inverse(Easing.glide, Double(path.stops[index]))
    }

    func trace(at t: Double) -> GestureFrame {
        var frame = GestureFrame()
        guard let path = tracePath else { return frame }
        let (start, end) = travel
        let liftEnd = end + 0.2
        let lift = Easing.easeIn(Easing.segment(t, end, liftEnd))
        let position = { (time: Double) -> CGPoint in path.point(at: Easing.glide(Easing.segment(time, start, end))) }
        let trailOpacity = 1 - Easing.segment(t, end + 0.05, liftEnd)
        var finger = Finger(position: position(t), scale: touchScale(t) * (1 - 0.18 * lift), opacity: appearance(t) * (1 - lift))
        frame.ripples = [Ripple(center: path.point(at: 0), progress: Easing.segment(t, 0.04, 0.42))]
        frame.guides = [path.resampled(count: 120)]
        if t > start, t < liftEnd,
            let trail = CometTrail.sampling(
                window: Self.traceWindow, at: t, since: start, width: 11, glowWidth: 18, opacity: trailOpacity, samples: 48,
                position: position)
        {
            frame.trails = [trail]
            finger.glow = trail.intensity * trail.opacity
        }
        frame.fingers = [finger]
        var glow: [Character: Double] = [:]
        let letters = tracedLetters
        for (index, letter) in letters.enumerated() {
            let visit = visitTime(ofLetter: index, on: path)
            let lit =
                Easing.segment(t, visit - 0.04, visit + 0.02)
                * (1 - Easing.segment(t, visit + Self.traceWindow, visit + Self.traceWindow + 0.3))
            glow[letter] = max(glow[letter] ?? 0, lit)
        }
        frame.keyGlow = glow
        if t < liftEnd {
            frame.ticks = wordBoundaries.filter { visitTime(ofLetter: $0, on: path) <= t }.map { path.point(at: path.stops[$0]) }
        }
        if demo == .sentence {
            var index = -1
            frame.reveals = demo.tracedWords.map { word in
                index += word.count
                let done = visitTime(ofLetter: index, on: path)
                return Easing.settle(Easing.segment(t, done, done + 0.4))
            }
            frame.effect = Easing.settle(Easing.segment(t, end, end + 0.5))
        } else {
            frame.effect = Easing.settle(Easing.segment(t, end, end + 0.45))
        }
        return frame
    }
}
