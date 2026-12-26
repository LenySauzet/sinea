import SwiftUI

nonisolated struct GestureChoreography: Sendable {
    static let swipeWindow = 0.2
    static let traceWindow = 0.3
    static let resetFadeIn = 0.15
    static let resetFadeOut = 0.22
    static let fireTime = 0.6

    let demo: GestureDemo
    let layout: StageLayout

    init(demo: GestureDemo) {
        self.demo = demo
        layout = StageLayout(layout: demo.layoutID)
    }

    var loopDuration: Double { demo.loopDuration }

    func frame(at time: Double) -> GestureFrame {
        let t = time.truncatingRemainder(dividingBy: loopDuration)
        var frame = motion(at: t < 0 ? t + loopDuration : t)
        frame.progress = t / loopDuration
        return frame
    }

    func resetOpacity(at time: Double) -> Double {
        let t = time.truncatingRemainder(dividingBy: loopDuration)
        if t < Self.resetFadeIn { return Easing.easeInOut(Easing.segment(t, 0, Self.resetFadeIn)) }
        return 1 - Easing.easeInOut(Easing.segment(t, loopDuration - Self.resetFadeOut, loopDuration))
    }

    var restingFrame: GestureFrame {
        var frame = motion(at: restingMoment)
        frame.trails = []
        frame.screenTrails = []
        frame.ripples = []
        frame.isFiring = false
        frame.isResting = true
        frame.fingers = frame.fingers.map { Finger(position: $0.position) }
        frame.effect = demo == .send || demo == .sendAsTraced ? 0.5 : 1
        frame.unfold = demo == .close ? 0 : 1
        frame.reveals = frame.reveals.map { _ in 1 }
        frame.caret = 1
        frame.keyPress = 0
        frame.keycapPress = frame.keycapPress.map { _ in 0 }
        frame.progress = 0
        if demo == .openFromPill { frame.pointer = nil }
        if let path = tracePath {
            let screen = path.resampled(count: 120)
            frame.screenTrails = [CometTrail(points: screen, width: 3, glowWidth: 7, opacity: 0.45)]
            frame.trails = [CometTrail(points: screen.map(layout.onPad), width: 5, glowWidth: 10, opacity: 0.4)]
            frame.keyGlow = Dictionary(tracedLetters.map { ($0, 0.4) }, uniquingKeysWith: max)
            frame.fingers = [Finger(position: layout.onPad(path.point(at: 0)))]
        } else {
            frame.trails = frame.guides.map { CometTrail(points: $0, width: 5, glowWidth: 10, opacity: 0.4) }
        }
        return frame
    }

    private var restingMoment: Double {
        switch demo {
        case .typeKey, .otherReadings: 0.3
        case .deleteLetter, .deleteWord, .undo, .redo: demo.editCommand?.primaryMotion.isTap == true ? 0.3 : 0.24
        case .moveCursor: 0.4
        default: 0.24
        }
    }

    private func perform(_ motion: TrackpadMotion, at t: Double) -> GestureFrame {
        let c = restingSpot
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

    private var restingSpot: CGPoint {
        CGPoint(x: layout.pad.midX, y: layout.pad.midY + layout.pad.height * 0.06)
    }

    private func motion(at t: Double) -> GestureFrame {
        let c = layout.padCenter
        let h = layout.pad.height
        let w = layout.pad.width
        switch demo {
        case .openAnywhere:
            var frame = swipe(count: 3, from: CGPoint(x: c.x, y: c.y - h * 0.24), by: CGVector(dx: 0, dy: h * 0.48), at: t)
            frame.unfold = unfold(at: t)
            return frame
        case .close:
            var frame = swipe(count: 2, from: CGPoint(x: c.x, y: c.y - h * 0.24), by: CGVector(dx: 0, dy: h * 0.48), at: t)
            frame.unfold = unfold(at: t)
            return frame
        case .send:
            var frame = swipe(count: 2, from: CGPoint(x: c.x, y: c.y + h * 0.24), by: CGVector(dx: 0, dy: -h * 0.48), at: t)
            frame.effect = departure(at: t)
            return frame
        case .openFromPill:
            var frame = swipe(count: 2, from: CGPoint(x: c.x, y: c.y + h * 0.24), by: CGVector(dx: 0, dy: -h * 0.48), at: t)
            frame.unfold = unfold(at: t)
            frame.pointer = CGPoint(x: layout.pillCenter.x + 9, y: layout.pillCenter.y - 1 - 3 * Easing.settle(Easing.segment(t, 0, 0.3)))
            return frame
        case .deleteLetter, .deleteWord, .undo, .redo:
            return perform(demo.editCommand?.primaryMotion ?? .twoFingerTap, at: t)
        case .moveCursor:
            return restThenMove(from: CGPoint(x: c.x + w * 0.16, y: restingSpot.y), by: -w * 0.34, at: t)
        case .typeKey:
            let key = layout.keyCenter("e").map(layout.onPad) ?? c
            return press(at: key, clicks: [0.5], key: "e", time: t)
        case .otherReadings:
            return press(at: CGPoint(x: c.x - w * 0.06, y: c.y - h * 0.04), clicks: [0.45, 0.63], key: nil, time: t)
        case .sendAsTraced:
            return keys(at: t)
        case .trace, .sentence:
            return trace(at: t)
        }
    }

    private func departure(at t: Double) -> Double {
        Easing.cubic(0.4, 0, 0.2, 1, Easing.segment(t, Self.fireTime, Self.fireTime + 0.8))
    }

    private func unfold(at t: Double) -> Double {
        let elapsed = max(t - Self.fireTime, 0)
        guard demo == .close else { return Motion.morphSpring.value(target: 1.0, time: elapsed) }
        return 1 - Motion.settleSpring.value(target: 1.0, time: elapsed)
    }

    private func hand(_ count: Int) -> [(offset: CGVector, delay: Double)] {
        switch count {
        case 1: [(CGVector(dx: 0, dy: 0), 0)]
        case 2: [(CGVector(dx: -13.5, dy: 1.5), 0.012), (CGVector(dx: 13.5, dy: -2.5), 0)]
        default: [(CGVector(dx: -26, dy: 3), 0.02), (CGVector(dx: 0, dy: -3), 0), (CGVector(dx: 26, dy: 1), 0.034)]
        }
    }

    private func touchScale(_ t: Double, start: Double = 0) -> Double {
        1.16 - 0.16 * Easing.spring(elapsed: t - start, duration: 0.3, bounce: 0.16)
    }

    private func appearance(_ t: Double, start: Double = 0) -> Double {
        Easing.easeInOut(Easing.segment(t, start, start + 0.16))
    }

    private static func swipeTravel(_ x: Double) -> Double { Easing.cubic(0.5, 0, 0.18, 1, x) }

    func swipe(count: Int, from origin: CGPoint, by delta: CGVector, at t: Double) -> GestureFrame {
        var frame = GestureFrame()
        let length = max(hypot(delta.dx, delta.dy), 0.0001)
        let direction = CGVector(dx: delta.dx / length, dy: delta.dy / length)
        let across = CGVector(dx: -direction.dy, dy: direction.dx)
        let landing = 0.06
        let start = 0.32
        let end = 0.74
        for (index, finger) in hand(count).enumerated() {
            let base = CGPoint(
                x: origin.x + across.dx * finger.offset.dx + direction.dx * finger.offset.dy,
                y: origin.y + across.dy * finger.offset.dx + direction.dy * finger.offset.dy)
            let drift = CGFloat(index - count / 2) * 0.9 + 2.2
            let position = { (time: Double) -> CGPoint in
                let progress = Easing.segment(time - finger.delay, start, end)
                let travel = CGFloat(Self.swipeTravel(progress))
                let bow = drift * CGFloat(sin(.pi * travel))
                let anticipation = CGFloat(2.5 * Easing.bump(Easing.segment(time - finger.delay, start - 0.12, start + 0.04)))
                return CGPoint(
                    x: base.x + delta.dx * travel + across.dx * bow - direction.dx * anticipation,
                    y: base.y + delta.dy * travel + across.dy * bow - direction.dy * anticipation)
            }
            let lift = Easing.easeIn(Easing.segment(t - finger.delay, end - 0.06, end + 0.14))
            let touch = landing + finger.delay
            var shown = Finger(
                position: position(t), scale: touchScale(t, start: touch) * (1 - 0.16 * lift),
                opacity: appearance(t, start: touch - 0.06) * (1 - lift))
            if t > start + finger.delay, t < end + 0.3,
                let trail = CometTrail.sampling(
                    window: Self.swipeWindow, at: t, since: start + finger.delay,
                    opacity: 1 - Easing.segment(t, end + 0.04, end + 0.3), position: position)
            {
                frame.trails.append(trail)
                shown.glow = trail.intensity * trail.opacity
            }
            frame.fingers.append(shown)
            frame.guides.append([base, CGPoint(x: base.x + delta.dx, y: base.y + delta.dy)])
            frame.ripples.append(Ripple(center: base, progress: Easing.segment(t, touch, touch + 0.4)))
        }
        frame.isFiring = t > Self.fireTime - 0.04 && t < Self.fireTime + 0.3
        frame.effect = Easing.settle(Easing.segment(t, Self.fireTime, Self.fireTime + 0.55))
        return frame
    }

    func tap(count: Int, at center: CGPoint, time t: Double) -> GestureFrame {
        var frame = GestureFrame()
        for finger in hand(count) {
            let point = CGPoint(x: center.x + finger.offset.dx, y: center.y + finger.offset.dy)
            let landing = 0.12 + finger.delay
            let down = Easing.easeInOut(Easing.segment(t, landing - 0.05, landing))
            let up = Easing.easeIn(Easing.segment(t, 0.3 + finger.delay * 0.5, 0.42 + finger.delay * 0.5))
            frame.fingers.append(
                Finger(
                    position: point,
                    scale: (1.18 - 0.18 * Easing.spring(elapsed: t - landing + 0.05, duration: 0.24, bounce: 0.2)) * (1 - 0.1 * up),
                    opacity: down * (1 - up)))
            frame.ripples.append(Ripple(center: point, progress: Easing.segment(t, landing, landing + 0.44)))
            frame.ripples.append(Ripple(center: point, progress: Easing.segment(t, landing + 0.1, landing + 0.6), strength: 0.8))
            frame.guides.append([point])
        }
        frame.isFiring = t > 0.14 && t < 0.44
        frame.effect = Easing.settle(Easing.segment(t, 0.24, 0.75))
        return frame
    }

    func press(at point: CGPoint, clicks: [Double], key: Character?, time t: Double) -> GestureFrame {
        var frame = GestureFrame()
        let lift = Easing.easeIn(Easing.segment(t, 1.0, 1.16))
        let squeeze = clicks.map { Easing.bump(Easing.segment(t, $0, $0 + 0.13)) }.max() ?? 0
        let approach = CGFloat(1 - Easing.settle(Easing.segment(t, 0.08, 0.4)))
        frame.fingers = [
            Finger(
                position: CGPoint(x: point.x - 5 * approach, y: point.y + 7 * approach),
                scale: touchScale(t, start: 0.1) * (1 - 0.1 * squeeze) * (1 - 0.16 * lift),
                opacity: appearance(t, start: 0.06) * (1 - lift),
                halo: squeeze)
        ]
        frame.ripples = clicks.enumerated().map { index, start in
            Ripple(center: point, progress: Easing.segment(t, start, start + 0.42), strength: index == 0 ? 1 : 0.85)
        }
        frame.guides = [[point]]
        if let key {
            let hover = 0.3 * appearance(t, start: 0.12)
            let lit = Easing.segment(t, clicks[0], clicks[0] + 0.05) * (1 - Easing.segment(t, clicks[0] + 0.35, clicks[0] + 0.75))
            frame.keyGlow = [key: max(hover * (1 - lift), lit)]
            frame.pressedKey = key
            frame.keyPress = squeeze
        }
        let fired = clicks.last ?? 0
        frame.isFiring = t > fired && t < fired + 0.28
        frame.effect = Easing.settle(Easing.segment(t, fired + 0.04, fired + 0.5))
        return frame
    }

    func restThenMove(from origin: CGPoint, by distance: CGFloat, at t: Double) -> GestureFrame {
        var frame = GestureFrame()
        let lift = Easing.easeIn(Easing.segment(t, 1.6, 1.78))
        let glide = { (time: Double) -> Double in Easing.cubic(0.45, 0, 0.25, 1, Easing.segment(time, 0.62, 1.55)) }
        for (index, finger) in hand(2).enumerated() {
            let base = CGPoint(x: origin.x + finger.offset.dx, y: origin.y + finger.offset.dy)
            let position = { (time: Double) -> CGPoint in
                let travel = CGFloat(glide(time - finger.delay))
                return CGPoint(x: base.x + distance * travel, y: base.y - CGFloat(index + 1) * 1.6 * CGFloat(sin(.pi * travel)))
            }
            var shown = Finger(
                position: position(t), scale: touchScale(t, start: finger.delay) * (1 - 0.16 * lift),
                opacity: appearance(t, start: finger.delay) * (1 - lift), halo: Easing.bump(Easing.segment(t, 0.18, 0.62)))
            if t > 0.62, t < 1.78,
                let trail = CometTrail.sampling(
                    window: Self.swipeWindow, at: t, since: 0.62, opacity: 1 - Easing.segment(t, 1.6, 1.78), position: position)
            {
                frame.trails.append(trail)
                shown.glow = trail.intensity * trail.opacity
            }
            frame.fingers.append(shown)
            frame.guides.append([base, CGPoint(x: base.x + distance, y: base.y)])
            frame.ripples.append(Ripple(center: base, progress: Easing.segment(t, finger.delay, finger.delay + 0.42)))
        }
        frame.caret = glide(t)
        frame.effect = frame.caret
        return frame
    }

    func keys(at t: Double) -> GestureFrame {
        var frame = GestureFrame()
        let release = Easing.segment(t, 0.95, 1.08)
        frame.keycapPress = demo.keycaps.indices.map { index in
            let start = 0.36 + 0.2 * Double(index)
            return Easing.settle(Easing.segment(t, start, start + 0.1)) * (1 - release)
        }
        frame.isFiring = t > 0.56 && t < 0.95
        frame.effect = departure(at: t)
        return frame
    }

    var tracePath: TracePath? {
        let pitch = layout.keyPitch
        let anchors = tracedLetters.enumerated().compactMap { index, letter in
            layout.keyCenter(letter).map {
                CGPoint(
                    x: $0.x + pitch * 0.12 * CGFloat(sin(Double(index) * 2.3 + 0.4)),
                    y: $0.y + pitch * 0.1 * CGFloat(cos(Double(index) * 1.7)))
            }
        }
        return anchors.count > 1 ? TracePath(through: anchors) : nil
    }

    var tracedLetters: [Character] {
        Array(demo.tracedWords.joined())
    }

    var travel: (start: Double, end: Double) {
        demo == .sentence ? (0.28, 3.4) : (0.28, 1.5)
    }

    func visitTime(ofLetter index: Int, on path: TracePath) -> Double {
        travel.start + (travel.end - travel.start) * path.beats[index]
    }

    func trace(at t: Double) -> GestureFrame {
        var frame = GestureFrame()
        guard let path = tracePath else { return frame }
        let (start, end) = travel
        let liftEnd = end + 0.18
        let lift = Easing.easeIn(Easing.segment(t, end - 0.02, liftEnd))
        let screen = { (time: Double) -> CGPoint in path.point(at: path.fraction(atBeat: Easing.segment(time, start, end))) }
        let pad = { (time: Double) -> CGPoint in layout.onPad(screen(time)) }
        let trailOpacity = 1 - Easing.segment(t, end + 0.04, liftEnd + 0.1)
        var finger = Finger(
            position: pad(t), scale: touchScale(t, start: 0.1) * (1 - 0.16 * lift), opacity: appearance(t, start: 0.04) * (1 - lift))
        frame.ripples = [Ripple(center: pad(0), progress: Easing.segment(t, 0.1, 0.5))]
        frame.guides = [path.resampled(count: 120).map(layout.onPad)]
        if t > start, t < liftEnd + 0.1 {
            if let trail = CometTrail.sampling(
                window: Self.traceWindow, at: t, since: start, width: 9, glowWidth: 16, opacity: trailOpacity, samples: 48, position: pad)
            {
                frame.trails = [trail]
                finger.glow = trail.intensity * trail.opacity
            }
            if let trail = CometTrail.sampling(
                window: Self.traceWindow * 1.6, at: t, since: start, width: 4, glowWidth: 9, opacity: trailOpacity, samples: 64,
                position: screen)
            {
                frame.screenTrails = [trail]
            }
        }
        frame.fingers = [finger]
        var glow: [Character: Double] = [:]
        for (index, letter) in tracedLetters.enumerated() {
            let visit = visitTime(ofLetter: index, on: path)
            let lit = Easing.segment(t, visit - 0.05, visit + 0.02) * (1 - Easing.segment(t, visit + 0.25, visit + 0.6))
            glow[letter] = max(glow[letter] ?? 0, lit)
        }
        frame.keyGlow = glow
        if demo == .sentence {
            var index = -1
            frame.reveals = demo.tracedWords.map { word in
                index += word.count
                let done = visitTime(ofLetter: index, on: path)
                return Easing.settle(Easing.segment(t, done + 0.05, done + 0.45))
            }
            frame.effect = Easing.settle(Easing.segment(t, end, end + 0.5))
        } else {
            frame.effect = Easing.settle(Easing.segment(t, end + 0.02, end + 0.5))
        }
        return frame
    }
}
