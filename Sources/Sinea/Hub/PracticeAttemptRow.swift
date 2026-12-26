import SineaCore
import SwiftUI

struct PracticeAttemptRow: View {
    let attempt: PracticeAttempt

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Space.l) {
            VStack(alignment: .leading, spacing: 3) {
                Text(sentence)
                    .font(.system(size: 13.5))
                    .foregroundStyle(Palette.Ink.primary)
                    .fixedSize(horizontal: false, vertical: true)
                if !readings.isEmpty {
                    Text(readings.joined(separator: " · "))
                        .textRole(.caption)
                        .foregroundStyle(Palette.Ink.tertiary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            VStack(alignment: .trailing, spacing: 3) {
                HStack(spacing: Space.xs) {
                    if attempt.isPerfect {
                        Image(systemName: "checkmark")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(Palette.Signal.success)
                    }
                    Text(attempt.isPerfect ? "Perfect" : DisplayFormat.percent(attempt.accuracy))
                        .font(.system(size: 12.5, weight: .semibold))
                        .foregroundStyle(Palette.Ink.primary)
                        .monospacedDigit()
                }
                Text(
                    "\(DisplayFormat.count(Int(attempt.wordsPerMinute.rounded()))) wpm · \(DisplayFormat.relative(attempt.date, now: .now))"
                )
                .textRole(.caption)
                .foregroundStyle(Palette.Ink.tertiary)
                .monospacedDigit()
            }
            .fixedSize()
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 11)
        .accessibilityElement(children: .combine)
    }

    private var sentence: AttributedString {
        let missed = Set(attempt.misses.map(\.word))
        var text = AttributedString()
        for (index, word) in attempt.words.enumerated() {
            if index > 0 { text += AttributedString(" ") }
            var styled = AttributedString(word)
            if missed.contains(index) {
                styled.underlineStyle = Text.LineStyle(pattern: .solid, color: Palette.Signal.warning)
            }
            text += styled
        }
        return text
    }

    private var readings: [String] {
        let words = attempt.words
        return attempt.misses.compactMap { miss in
            guard let reading = miss.reading, words.indices.contains(miss.word) else { return nil }
            return "“\(words[miss.word].trimmingCharacters(in: .punctuationCharacters))” read as “\(reading)”"
        }
    }
}
