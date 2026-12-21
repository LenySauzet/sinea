import Foundation
import SineaCore

extension TypingSession {
    private static let glideScale = CGSize(width: 1100, height: 520)
    private static let pressSettling: Duration = .milliseconds(70)

    var isGliding: Bool {
        state.caretGlide != nil
    }

    func glideCaret(_ event: RestingHoldRecognizer.Event) {
        switch event {
        case .began:
            guard recording == nil, ink == nil, state.composing == nil else { return }
            clickedDuringContact = true
            cascade?.cancel()
            state.animatesEdits = false
            state.caretGlide = CaretGlide()
            haptics.play(.structure)
        case .moved(let delta):
            guard ContinuousClock.now >= glideSteadyAt else { return }
            state.caretGlide?.travel.width += CGFloat(delta.x) * Self.glideScale.width
            state.caretGlide?.travel.height -= CGFloat(delta.y) * Self.glideScale.height
        case .ended:
            guard state.caretGlide != nil else { return }
            state.caretGlide = nil
            haptics.play(.step)
            correctable = nil
            edited()
        }
    }

    func holdGlideSelection() {
        guard var glide = state.caretGlide, glide.selectionAnchor == nil else { return }
        glide.selectionAnchor = glide.reach ?? state.draft.caret
        glide.keptReach = nil
        state.caretGlide = glide
        glideSteadyAt = .now + Self.pressSettling
        haptics.play(.step)
    }

    func releaseGlideSelection() {
        guard var glide = state.caretGlide, glide.selectionAnchor != nil else { return }
        glide.selectionAnchor = nil
        glide.keptReach = state.draft.selection.isEmpty ? nil : glide.reach
        state.caretGlide = glide
    }

    func placeGlidingCaret(at offset: Int) {
        guard var glide = state.caretGlide else { return }
        let bounded = min(max(offset, 0), state.draft.text.count)
        glide.reach = bounded
        if glide != state.caretGlide { state.caretGlide = glide }
        guard glide.selectionAnchor != nil || glide.keptReach == nil else { return }
        let range = glide.selectionAnchor.map { min($0, bounded)..<max($0, bounded) } ?? bounded..<bounded
        state.selectionFocus = range.isEmpty ? nil : bounded
        guard range != state.draft.selection else { return }
        state.draft.select(range)
    }
}
