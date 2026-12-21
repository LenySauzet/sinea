import SineaCore
import SwiftUI

struct SentencePrompt: View {
    let prompt: String
    let typing: TypingState

    private var target: Int {
        Tokenizer.words(in: prompt).count
    }

    private var written: Int {
        let composing = typing.composing.map { $0.isEmpty ? 0 : 1 } ?? 0
        return min(Tokenizer.words(in: typing.draft.text).count + composing, target)
    }

    var body: some View {
        HStack(spacing: Space.m) {
            HStack(alignment: .firstTextBaseline, spacing: Space.s) {
                Text("Try:")
                    .textRole(.callout)
                    .foregroundStyle(.white.opacity(0.6))
                Text("“\(prompt)”")
                    .displayRole(.quote)
                    .foregroundStyle(.white)
            }
            HStack(spacing: 6) {
                Circle()
                    .fill(written == target ? Palette.Signal.success : Palette.Signal.accent)
                    .frame(width: 6, height: 6)
                Text("\(written) of \(target) words")
                    .textRole(.callout)
                    .slidingNumber(Double(written))
                    .foregroundStyle(.white.opacity(0.75))
            }
            .padding(.horizontal, 10)
            .frame(height: 26)
            .background(Capsule(style: .continuous).fill(.white.opacity(0.07)))
            .overlay(Capsule(style: .continuous).strokeBorder(.white.opacity(0.08), lineWidth: 0.5))
        }
        .accessibilityElement(children: .combine)
    }
}
