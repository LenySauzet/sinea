import SwiftUI

nonisolated enum Motion {
    static let morphSpring = Spring(duration: 0.3, bounce: 0.12)
    static let morph = Animation.spring(morphSpring)
    static let collapse = Animation.spring(duration: 0.26, bounce: 0)
    static let reveal = Animation.spring(duration: 0.3, bounce: 0)
    static let disclose = Animation.spring(duration: 0.42, bounce: 0)
    static let discloseIn = Animation.easeOut(duration: 0.3).delay(0.06)
    static let discloseOut = Animation.easeIn(duration: 0.16)
    static let settleSpring = Spring(duration: 0.32, bounce: 0.1)
    static let settle = Animation.spring(settleSpring)
    static let quick = Animation.snappy(duration: 0.16)
    static let exit = Animation.easeOut(duration: 0.14)
    static let depart = Animation.easeOut(duration: 0.6)
}

extension AnyTransition {
    static func materialize(scale: Double = 0.94, blur: Double = 10, anchor: UnitPoint = .center) -> AnyTransition {
        .modifier(
            active: Materialize(progress: 0, scale: scale, blur: blur, anchor: anchor),
            identity: Materialize(progress: 1, scale: scale, blur: blur, anchor: anchor)
        )
    }

    static func disclose(reduceMotion: Bool) -> AnyTransition {
        guard !reduceMotion else { return .opacity }
        let modifier = AnyTransition.modifier(active: Disclosure(progress: 0), identity: Disclosure(progress: 1))
        return .asymmetric(insertion: modifier.animation(Motion.discloseIn), removal: modifier.animation(Motion.discloseOut))
    }

    static func crossfade(reduceMotion: Bool) -> AnyTransition {
        .asymmetric(
            insertion: .opacity.animation(Motion.adaptive(Motion.fadeIn, reduceMotion: reduceMotion)),
            removal: .opacity.animation(Motion.adaptive(Motion.fadeOut, reduceMotion: reduceMotion)))
    }

    static func row(reduceMotion: Bool) -> AnyTransition {
        guard !reduceMotion else { return .opacity }
        let reveal = AnyTransition(RowReveal())
        return .asymmetric(
            insertion: reveal.combined(with: .opacity.animation(Motion.fadeIn)),
            removal: reveal.combined(with: .opacity.animation(Motion.fadeOut)))
    }

    static var lift: AnyTransition {
        .modifier(active: Lift(progress: 0), identity: Lift(progress: 1)).animation(Motion.depart)
    }

    static var word: AnyTransition {
        .asymmetric(
            insertion: .materialize(scale: 0.9, blur: 6, anchor: .leading),
            removal: .materialize(scale: 1, blur: 4)
        )
    }
}
