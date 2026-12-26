import CoreGraphics
import Testing

@testable import Sinea

struct GestureChoreographyTests {
    private let send = GestureChoreography(demo: .send)
    private let trace = GestureChoreography(demo: .trace)

    private func distance(_ a: CGPoint, _ b: CGPoint) -> CGFloat {
        hypot(a.x - b.x, a.y - b.y)
    }

    @Test func curvesStartAtZeroAndLandOnOne() {
        for curve in [Easing.flick, Easing.glide, Easing.settle, Easing.easeIn] {
            #expect(abs(curve(0)) < 0.001)
            #expect(abs(curve(1) - 1) < 0.001)
        }
        #expect(Easing.flick(0.3) > 0.5)
        #expect(Easing.flick(0.3) > Easing.glide(0.3) * 2)
        #expect(Easing.glide(0.5) > 0.4 && Easing.glide(0.5) < 0.75)
        #expect(abs(Easing.spring(elapsed: 1, duration: 0.28, bounce: 0.18) - 1) < 0.01)
        #expect(Easing.spring(elapsed: 0.2, duration: 0.28, bounce: 0.18) > 1)
        #expect(abs(Easing.glide(Easing.inverse(Easing.glide, 0.37)) - 0.37) < 0.001)
    }

    @Test func sendTravelsHalfThePadUpwardsWithTwoFingersSideBySide() {
        let start = send.frame(at: 0.1).fingers
        let end = send.frame(at: 0.9).fingers
        #expect(start.count == 2)
        #expect(abs(start[1].position.x - start[0].position.x - 27) < 0.01)
        #expect(start[0].position.y != start[1].position.y)
        let travel = start[1].position.y - end[1].position.y
        #expect(abs(travel - send.layout.pad.height * 0.48) < 0.5)
        #expect(send.layout.pad.contains(end[0].position))
    }

    @Test func fingersAnticipateAgainstTheDirectionBeforeTheyTravel() {
        let rest = send.frame(at: 0.19).fingers[1].position
        let anticipated = send.frame(at: 0.28).fingers[1].position
        #expect(anticipated.y > rest.y)
        #expect(anticipated.y - rest.y <= 2.5)
    }

    @Test func fingersLandOneAfterTheOtherWithASpringAndLiftAway() {
        #expect(send.frame(at: 0).fingers[1].opacity == 0)
        #expect(abs(send.frame(at: 0.06).fingers[1].scale - 1.16) < 0.01)
        #expect(send.frame(at: 0.04).fingers[0].opacity < send.frame(at: 0.04).fingers[1].opacity)
        #expect(stride(from: 0.1, through: 0.3, by: 0.01).contains { send.frame(at: $0).fingers[1].scale < 1 })
        #expect(send.frame(at: 0.2).fingers.allSatisfy { $0.opacity == 1 })
        #expect(send.frame(at: 0.92).fingers.allSatisfy { $0.opacity < 0.01 })
    }

    @Test func theTrailIsTheLastFifthOfASecondSoItShrinksAsTheFingerSlows() {
        #expect(send.frame(at: 0.31).trails.isEmpty)
        #expect(send.frame(at: 1.08).trails.isEmpty)
        let lengths = [0.56, 0.62, 0.68, 0.74, 0.8].map { send.frame(at: $0).trails[1].length }
        #expect(lengths[0] > lengths[1])
        #expect(lengths[1] > lengths[2])
        #expect(lengths[2] > lengths[3])
        #expect(lengths[4] < lengths[0] / 5)
        let head = send.frame(at: 0.5)
        #expect(distance(head.trails[1].head, head.fingers[1].position) < 0.001)
    }

    @Test func aFasterFingerLeavesALongerWiderTrail() {
        let fast = send.frame(at: 0.5).trails[1]
        let slow = send.frame(at: 0.72).trails[1]
        #expect(fast.length > slow.length * 2)
        #expect(fast.widths(maximum: 15).last! > slow.widths(maximum: 15).last!)
        #expect(fast.widths(maximum: 15).first! == 0)
    }

    @Test func theChipsLightAndTheEffectSettlesWhenTheGestureFires() {
        #expect(!send.frame(at: 0.5).isFiring)
        #expect(send.frame(at: 0.7).isFiring)
        #expect(!send.frame(at: 0.95).isFiring)
        #expect(send.frame(at: 0.6).effect == 0)
        #expect(send.frame(at: 1.2).effect > 0.85)
        #expect(send.frame(at: 1.45).effect == 1)
    }

    @Test func theLoopRepeatsExactlyAndTheDraftResetsAcrossTheSeam() {
        for time in [0.05, 0.5, 1.3, 2.2] {
            for later in [time + send.loopDuration, time + 3 * send.loopDuration] {
                let a = send.frame(at: later)
                let b = send.frame(at: time)
                #expect(zip(a.fingers, b.fingers).allSatisfy { distance($0.position, $1.position) < 0.001 })
                #expect(abs(a.effect - b.effect) < 0.001)
                #expect(a.trails.count == b.trails.count)
            }
        }
        #expect(send.resetOpacity(at: 0) == 0)
        #expect(send.resetOpacity(at: 1.5) == 1)
        #expect(send.resetOpacity(at: send.loopDuration - 0.001) < 0.01)
        #expect(send.frame(at: send.loopDuration - 0.01).effect == 1)
        #expect(send.frame(at: send.loopDuration).effect == 0)
    }

    @Test func thePadMapsOntoTheWidgetKeyboard() {
        let layout = trace.layout
        let keyboard = layout.keyboard
        #expect(
            distance(layout.onPad(CGPoint(x: keyboard.minX, y: keyboard.minY)), CGPoint(x: layout.pad.minX, y: layout.pad.minY)) < 0.001)
        #expect(
            distance(layout.onPad(CGPoint(x: keyboard.maxX, y: keyboard.maxY)), CGPoint(x: layout.pad.maxX, y: layout.pad.maxY)) < 0.001)
        #expect(layout.panel.maxY < layout.pad.minY)
        #expect(layout.panel.contains(keyboard))
        #expect(GestureChoreography(demo: .sentence).layout.pad == layout.pad)
    }

    @Test func theTraceSpellsSineaThroughTheRealKeysOnBothSurfaces() {
        let layout = trace.layout
        let keys = Array("sinea").map { layout.keyCenter($0)! }
        let path = trace.tracePath!
        #expect(path.stops.count == 5)
        #expect(zip(path.stops, path.stops.dropFirst()).allSatisfy { $0 < $1 })
        #expect(zip(path.beats, path.beats.dropFirst()).allSatisfy { $0 < $1 })
        for (index, key) in keys.enumerated() {
            let visit = trace.visitTime(ofLetter: index, on: path)
            #expect(distance(trace.frame(at: visit).fingers[0].position, layout.onPad(key)) < 4)
            #expect(distance(path.point(at: path.stops[index]), key) < layout.keyPitch * 0.2)
        }
        #expect(!trace.frame(at: 0.9).screenTrails.isEmpty)
    }

    @Test func theFingerSlowsOnEachLetterAndHurriesBetweenThem() {
        let path = trace.tracePath!
        func speed(_ beat: Double) -> Double { (path.fraction(atBeat: beat + 0.005) - path.fraction(atBeat: beat - 0.005)) / 0.01 }
        let middle = (path.beats[1] + path.beats[2]) / 2
        #expect(speed(middle) > speed(path.beats[1]) * 1.5)
        #expect(speed(path.beats[1]) > 0)
    }

    @Test func tracedKeysLightAsTheTrailCoversThemThenFade() {
        let path = trace.tracePath!
        let visitN = trace.visitTime(ofLetter: 2, on: path)
        #expect((trace.frame(at: visitN - 0.1).keyGlow["n"] ?? 0) == 0)
        #expect((trace.frame(at: visitN + 0.1).keyGlow["n"] ?? 0) == 1)
        #expect((trace.frame(at: visitN + 0.7).keyGlow["n"] ?? 0) == 0)
        #expect(trace.frame(at: 0.9).trails[0].length > 30)
        #expect(trace.frame(at: 1.85).trails.isEmpty)
        #expect(trace.frame(at: 1.5).effect == 0)
        #expect(trace.frame(at: 2.1).effect > 0.99)
    }

    @Test func theWholeSentenceRevealsItsWordsInOrder() {
        let sentence = GestureChoreography(demo: .sentence)
        #expect(sentence.loopDuration == 4.4)
        for time in stride(from: 0.0, through: 4.3, by: 0.1) {
            let reveals = sentence.frame(at: time).reveals
            #expect(reveals.count == 3)
            #expect(reveals[0] >= reveals[1] && reveals[1] >= reveals[2])
        }
        #expect(sentence.frame(at: 0.3).reveals.allSatisfy { $0 == 0 })
        #expect(sentence.frame(at: 3.9).reveals.allSatisfy { $0 > 0.99 })
    }

    @Test func aTwoFingerTapRipplesTwicePerFinger() {
        let tap = GestureChoreography(demo: .deleteLetter).frame(at: 0.3)
        #expect(tap.fingers.count == 2)
        #expect(tap.ripples.count == 4)
        #expect(tap.ripples.filter(\.isVisible).count == 4)
        #expect(tap.ripples[1].strength == 0.8)
        #expect(GestureChoreography(demo: .deleteWord).frame(at: 0.3).fingers.count == 3)
    }

    @Test func everyDemoHasACalmRestingFrame() {
        for demo in GestureDemo.allCases {
            let rest = GestureChoreography(demo: demo).restingFrame
            #expect(rest.isResting)
            #expect(rest.effect == (demo.keycaps.isEmpty && demo != .send ? 1 : 0.5))
            #expect(!rest.isFiring)
            #expect(rest.ripples.isEmpty)
            #expect(rest.fingers.allSatisfy { $0.opacity == 1 && $0.scale == 1 })
            #expect(GesturePhase(rest).step == 0)
        }
    }

    @Test func theKeyboardSpringsOpenWhenTheSwipeFiresAndShutWhenItCloses() {
        for demo in [GestureDemo.openAnywhere, .openFromPill] {
            let open = GestureChoreography(demo: demo)
            #expect(open.frame(at: GestureChoreography.fireTime).unfold == 0)
            #expect(stride(from: 0.8, through: 1.3, by: 0.01).contains { open.frame(at: $0).unfold > 1 })
            #expect(abs(open.frame(at: 2.2).unfold - 1) < 0.01)
            #expect(open.restingFrame.unfold == 1)
        }
        let close = GestureChoreography(demo: .close)
        #expect(close.frame(at: 0.3).unfold == 1)
        #expect(abs(close.frame(at: 2.2).unfold) < 0.01)
        #expect(close.restingFrame.unfold == 0)
        #expect(GestureChoreography(demo: .send).frame(at: 1.5).unfold == 0)
    }

    @Test func thePhaseCountsTwentyFourStepsPerLoop() {
        #expect(GesturePhase(send.frame(at: 0)).step == 1)
        #expect(GesturePhase(send.frame(at: send.loopDuration / 2)).step == 13)
        #expect(GesturePhase(send.frame(at: send.loopDuration - 0.01)).step == 24)
    }
}
