import SineaCore
import SwiftUI

struct HintBar: View {
    private struct Hint: Identifiable {
        let glyph: KeyGlyph.Content
        let label: String
        var isProminent = false

        var id: String { label }
    }

    let typing: TypingState
    let settings: SettingsStore
    let isRevising: Bool

    @State private var hintsWidth: CGFloat = 0
    @State private var revisionWidth: CGFloat = 0

    var body: some View {
        let shape = Capsule(style: .continuous)
        let width = isRevising ? revisionWidth : hintsWidth
        let hints = self.hints
        let hintIDs = hints.map(\.id)
        ZStack {
            hintRow(hints)
                .fixedSize()
                .hidden()
                .onGeometryChange(for: CGFloat.self, of: \.size.width) { measure($0, into: $hintsWidth) }
            ZStack {
                hintRow(hints)
                    .fixedSize()
                    .id(hintIDs)
                    .transition(
                        .asymmetric(
                            insertion: .materialize(scale: 0.96, blur: 6).animation(Motion.settle.delay(0.08)),
                            removal: .materialize(scale: 0.96, blur: 6).animation(Motion.exit)
                        ))
            }
            .animation(Motion.settle, value: hintIDs)
            .modifier(Materialize(progress: isRevising ? 0 : 1, scale: 0.92, blur: 8))
            RevisionLabel(isSpinning: isRevising)
                .onGeometryChange(for: CGFloat.self, of: \.size.width) { measure($0, into: $revisionWidth) }
                .modifier(Materialize(progress: isRevising ? 1 : 0, scale: 0.92, blur: 8))
        }
        .frame(maxWidth: .infinity)
        .frame(height: Metrics.pillSlotHeight)
        .mask { shape.frame(width: width) }
        .background { shape.fill(Palette.surface).frame(width: width) }
        .overlay { shape.strokeBorder(Palette.surfaceStroke, lineWidth: 1).frame(width: width) }
        .overlay { RevisionBorder(cornerRadius: Metrics.pillSlotHeight / 2, isActive: isRevising).frame(width: width) }
        .animation(Motion.settle, value: isRevising)
        .animation(Motion.settle, value: hintsWidth)
    }

    private func measure(_ width: CGFloat, into binding: Binding<CGFloat>) {
        var transaction = Transaction()
        transaction.disablesAnimations = binding.wrappedValue == 0
        withTransaction(transaction) { binding.wrappedValue = width }
    }

    private func hintRow(_ hints: [Hint]) -> some View {
        HStack(spacing: 12) {
            ForEach(hints) { hint in
                HStack(spacing: 5) {
                    KeyGlyph(content: hint.glyph, isProminent: hint.isProminent)
                    Text(hint.label)
                        .foregroundStyle(hint.isProminent ? Palette.primaryText : Palette.secondaryText)
                }
            }
        }
        .font(.system(size: 11, weight: .medium))
        .lineLimit(1)
        .padding(.leading, Metrics.pillInset)
        .padding(.trailing, Metrics.pillLabelInset)
    }

    private var hints: [Hint] {
        if let prompt = typing.phrasePrompt { return recordingHints(prompt) }
        if let glide = typing.caretGlide {
            return [
                Hint(glyph: .symbol("hand.point.up.left.and.text"), label: "move"),
                Hint(
                    glyph: .symbol("cursorarrow.click"), label: glide.selectionAnchor == nil ? "hold to select" : "selecting",
                    isProminent: glide.selectionAnchor != nil),
                Hint(glyph: .symbol("hand.raised"), label: "lift to place"),
            ]
        }
        var hints = [Hint(glyph: .symbol("hand.tap"), label: "trace")]
        if typing.language != settings.language {
            hints.append(Hint(glyph: .text(typing.language.rawValue.uppercased()), label: "detected"))
        }
        if typing.replacesSelection {
            hints.append(Hint(glyph: .symbol("character.cursor.ibeam"), label: "replaces selection"))
        }
        hints.append(Hint(glyph: .symbol("arrow.up"), label: "send", isProminent: !typing.draft.isEmpty))
        hints.append(Hint(glyph: .text("3↓"), label: "close"))
        return hints
    }

    private func recordingHints(_ prompt: PhrasePrompt) -> [Hint] {
        var hints: [Hint] = []
        if prompt.isFinished {
            hints.append(Hint(glyph: .symbol("arrow.up"), label: "finish", isProminent: true))
        } else if let verdict = prompt.verdict, !verdict.isPerfect {
            hints.append(Hint(glyph: .symbol("hand.tap"), label: "retry", isProminent: true))
            hints.append(Hint(glyph: .symbol("arrow.up"), label: "next"))
        } else if prompt.isTraced {
            hints.append(Hint(glyph: .symbol("hand.tap"), label: "trace again"))
            hints.append(Hint(glyph: .symbol("arrow.up"), label: "next", isProminent: !prompt.isReading))
        } else {
            hints.append(Hint(glyph: .symbol("hand.tap"), label: "trace the sentence"))
            hints.append(Hint(glyph: .symbol("arrow.up"), label: "skip"))
        }
        if prompt.canGoBack {
            hints.append(Hint(glyph: .symbol("arrow.down"), label: "back"))
        }
        return hints
    }
}
