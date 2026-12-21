import SineaCore
import SwiftUI

struct KeyboardSurface: View {
    let typing: TypingState
    let onInput: (KeyboardInput) -> Void

    var body: some View {
        let layout = typing.layout
        let size = Metrics.keyboardSize(layout)
        ZStack(alignment: .topLeading) {
            keys(.body)
            LiveTrail(typing: typing)
            keys(.label)
                .opacity(typing.caretGlide == nil ? 1 : 0)
                .animation(Motion.quick, value: typing.caretGlide == nil)
            PointerSurface(layoutSize: layout.size, onInput: onInput)
        }
        .frame(width: size.width, height: size.height, alignment: .topLeading)
    }

    private func keys(_ layer: KeyCap.Layer) -> some View {
        ForEach(typing.layout.keys) { key in
            KeyCap(key: key, layer: layer, appearance: appearance(of: key))
                .frame(width: CGFloat(key.width) * Metrics.keyPitch - Metrics.keyGap, height: Metrics.keyPitch - Metrics.keyGap)
                .offset(
                    x: CGFloat(key.origin.x) * Metrics.keyPitch + Metrics.keyGap / 2,
                    y: CGFloat(key.origin.y) * Metrics.keyPitch + Metrics.keyGap / 2
                )
        }
        .allowsHitTesting(false)
    }

    private func appearance(of key: Key) -> KeyCap.Appearance {
        let isTracing = !typing.emphasizedLetters.isEmpty
        let isQuestionMark = key.role == .symbol("?") && typing.expectsQuestion && !isTracing
        let isEmphasized = isQuestionMark || (key.letter.map(typing.emphasizedLetters.contains) ?? false)
        return KeyCap.Appearance(
            shift: typing.shift,
            isUnderPointer: key.id == typing.contactKeyID,
            isPressed: key.id == typing.flashedKeyID,
            isEmphasized: isEmphasized,
            isDimmed: isTracing && !isEmphasized,
            isPrimaryAction: key.role == .newline && !typing.draft.isEmpty
        )
    }
}

private struct LiveTrail: View {
    let typing: TypingState

    var body: some View {
        TrailView(trail: typing.trail, scale: Metrics.keyPitch)
    }
}
