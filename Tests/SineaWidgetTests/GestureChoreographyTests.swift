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

    @Test func sendTravelsHalfThePadUpwardsWithTwoFingers() {
        let start = send.frame(at: 0.1).fingers
        let end = send.frame(at: 0.86).fingers
        #expect(start.count == 2)
        #expect(abs(start[0].position.x - start[1].position.x - -30) < 0.01)
        let travel = start[0].position.y - end[0].position.y
        #expect(abs(travel - send.layout.pad.height * 0.5) < 0.5)
        #expect(send.layout.pad.contains(end[0].position))
    }

    @Test func fingersAnticipateAgainstTheDirectionBeforeTheyTravel() {
        let rest = send.frame(at: 0.17).fingers[0].position
        let anticipated = send.frame(at: 0.25).fingers[0].position
        #expect(anticipated.y > rest.y)
        #expect(anticipated.y - rest.y <= 3)
    }

    @Test func fingersLandWithASpringAndLiftAway() {
        #expect(send.frame(at: 0).fingers[0].opacity == 0)
        #expect(abs(send.frame(at: 0.04).fingers[0].scale - 1.18) < 0.05)
        #expect(stride(from: 0.1, through: 0.3, by: 0.01).contains { send.frame(at: $0).fingers[0].scale < 1 })
        #expect(send.frame(at: 0.2).fingers[0].opacity == 1)
        #expect(send.frame(at: 1.05).fingers[0].opacity < 0.01)
    }

    @Test func theTrailIsTheLastFifthOfASecondSoItShrinksAsTheFingerSlows() {
        #expect(send.frame(at: 0.29).trails.isEmpty)
        #expect(send.frame(at: 1.06).trails.isEmpty)
        let lengths = [0.38, 0.5, 0.65, 0.8, 0.84].map { send.frame(at: $0).trails[0].length }
        #expect(lengths[1] > lengths[2])
        #expect(lengths[2] > lengths[3])
        #expect(lengths[3] > lengths[4])
        #expect(lengths[4] < lengths[1] / 10)
        let head = send.frame(at: 0.5)
        #expect(distance(head.trails[0].head, head.fingers[0].position) < 0.001)
    }

    @Test func aFasterFingerLeavesALongerWiderTrail() {
        let fast = send.frame(at: 0.45).trails[0]
        let slow = send.frame(at: 0.75).trails[0]
        #expect(fast.length > slow.length * 3)
        #expect(fast.widths(maximum: 15).last! > slow.widths(maximum: 15).last!)
        #expect(fast.widths(maximum: 15).first! == 0)
    }

    @Test func theChipsLightAndTheEffectSettlesWhenTheGestureFires() {
        #expect(!send.frame(at: 0.6).isFiring)
        #expect(send.frame(at: 0.8).isFiring)
        #expect(!send.frame(at: 1).isFiring)
        #expect(send.frame(at: 0.7).effect == 0)
        #expect(send.frame(at: 1.2).effect > 0.999)
    }

    @Test func theLoopRepeatsExactlyAndTheStripFadesAcrossTheSeam() {
        for time in [0.05, 0.5, 1.3, 2.2] {
            for later in [time + send.loopDuration, time + 3 * send.loopDuration] {
                let a = send.frame(at: later)
                let b = send.frame(at: time)
                #expect(zip(a.fingers, b.fingers).allSatisfy { distance($0.position, $1.position) < 0.001 })
                #expect(abs(a.effect - b.effect) < 0.001)
                #expect(a.trails.count == b.trails.count)
            }
        }
        #expect(send.stripOpacity(at: 0) == 0)
        #expect(send.stripOpacity(at: 1.5) == 1)
        #expect(send.stripOpacity(at: send.loopDuration - 0.001) < 0.01)
        #expect(send.frame(at: send.loopDuration - 0.01).effect == 1)
        #expect(send.frame(at: send.loopDuration).effect == 0)
    }

    @Test func theTraceSpellsSineaThroughTheRealKeys() {
        let keys = Array("sinea").map { trace.layout.keyCenter($0)! }
        #expect(distance(trace.frame(at: 0.2).fingers[0].position, keys[0]) < 0.01)
        #expect(distance(trace.frame(at: 1.31).fingers[0].position, keys[4]) < 0.01)
        let path = trace.tracePath!
        #expect(path.stops.count == 5)
        #expect(zip(path.stops, path.stops.dropFirst()).allSatisfy { $0 < $1 })
        for (index, key) in keys.enumerated() {
            let visit = trace.visitTime(ofLetter: index, on: path)
            #expect(distance(trace.frame(at: visit).fingers[0].position, key) < 0.5)
        }
    }

    @Test func tracedKeysLightAsTheTrailCoversThemThenFade() {
        let path = trace.tracePath!
        let visitN = trace.visitTime(ofLetter: 2, on: path)
        #expect((trace.frame(at: visitN - 0.1).keyGlow["n"] ?? 0) == 0)
        #expect((trace.frame(at: visitN + 0.1).keyGlow["n"] ?? 0) == 1)
        #expect((trace.frame(at: visitN + 0.7).keyGlow["n"] ?? 0) == 0)
        #expect(trace.frame(at: 0.9).trails[0].length > 40)
        #expect(trace.frame(at: 1.6).trails.isEmpty)
        #expect(trace.frame(at: 1.3).effect == 0)
        #expect(trace.frame(at: 1.8).effect > 0.99)
    }

    @Test func theWholeSentenceRevealsItsWordsInOrder() {
        let sentence = GestureChoreography(demo: .sentence)
        #expect(sentence.loopDuration == 4.2)
        for time in stride(from: 0.0, through: 4.1, by: 0.1) {
            let reveals = sentence.frame(at: time).reveals
            #expect(reveals.count == 3)
            #expect(reveals[0] >= reveals[1] && reveals[1] >= reveals[2])
        }
        #expect(sentence.frame(at: 0.3).reveals.allSatisfy { $0 == 0 })
        #expect(sentence.frame(at: 3.9).reveals.allSatisfy { $0 > 0.99 })
        #expect(sentence.frame(at: 3.0).ticks.count == 2)
        #expect(sentence.frame(at: 0.5).ticks.isEmpty)
    }

    @Test func aTwoFingerTapRipplesTwicePerFinger() {
        let tap = GestureChoreography(demo: .deleteLetter).frame(at: 0.3)
        #expect(tap.fingers.count == 2)
        #expect(tap.ripples.count == 4)
        #expect(tap.ripples.filter(\.isVisible).count == 4)
        #expect(tap.ripples[1].strength == 0.85)
        #expect(GestureChoreography(demo: .deleteWord).frame(at: 0.3).fingers.count == 3)
    }

    @Test func everyDemoHasACalmRestingFrame() {
        for demo in GestureDemo.allCases {
            let rest = GestureChoreography(demo: demo).restingFrame
            #expect(rest.isResting)
            #expect(rest.effect == 1)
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
