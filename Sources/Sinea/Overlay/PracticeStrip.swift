import SineaCore
import SwiftUI

struct PracticeStrip: View {
    private static let shownReadings = 2

    let prompt: PhrasePrompt
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        HStack(spacing: 12) {
            ZStack(alignment: .leading) {
                if let verdict = prompt.verdict {
                    verdictLine(verdict)
                        .transition(.opacity)
                } else {
                    progressBar
                        .transition(.opacity)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if !prompt.isFinished {
                Text("\(prompt.number)/\(prompt.total)")
                    .font(.system(size: 12, weight: .medium).monospacedDigit())
                    .foregroundStyle(Palette.secondaryText)
            }
        }
        .padding(.horizontal, 14)
        .animation(Motion.adaptive(Motion.state, reduceMotion: reduceMotion), value: prompt.verdict)
        .animation(Motion.adaptive(Motion.layout, reduceMotion: reduceMotion), value: prompt.position)
    }

    private var progressBar: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule().fill(Color.white.opacity(0.08))
                Capsule()
                    .fill(LinearGradient(gradient: Palette.trailGradient, startPoint: .leading, endPoint: .trailing))
                    .frame(width: max(proxy.size.width * prompt.progress, 4))
            }
        }
        .frame(height: 4)
        .accessibilityLabel("Practice progress")
        .accessibilityValue("\(prompt.number) of \(prompt.total)")
    }

    private func verdictLine(_ verdict: PracticeVerdict) -> some View {
        let readings = verdict.words.compactMap { word -> String? in
            guard case .misread(let reading) = word.mark else { return nil }
            return "read “\(reading)” for “\(word.text.trimmingCharacters(in: .punctuationCharacters))”"
        }
        return ViewThatFits(in: .horizontal) {
            verdictText(verdict, readings: Array(readings.prefix(Self.shownReadings)))
            verdictText(verdict, readings: Array(readings.prefix(1)))
            verdictText(verdict, readings: [])
        }
        .accessibilityElement(children: .combine)
    }

    private func verdictText(_ verdict: PracticeVerdict, readings: [String]) -> some View {
        HStack(spacing: 6) {
            if verdict.isPerfect {
                Image(systemName: "checkmark")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(LinearGradient(gradient: Palette.trailGradient, startPoint: .leading, endPoint: .trailing))
            }
            Text(Self.title(of: verdict))
                .foregroundStyle(Palette.primaryText)
            if verdict.wordsPerMinute > 0 {
                separator
                Text("\(DisplayFormat.count(Int(verdict.wordsPerMinute.rounded()))) wpm")
                    .monospacedDigit()
                    .foregroundStyle(Palette.secondaryText)
            }
            ForEach(readings, id: \.self) { reading in
                separator
                Text(reading).foregroundStyle(Palette.Signal.warning)
            }
        }
        .font(.system(size: 12.5, weight: .medium))
        .lineLimit(1)
        .fixedSize()
    }

    private var separator: some View {
        Text("·").foregroundStyle(Palette.tertiaryText)
    }

    static func title(of verdict: PracticeVerdict) -> String {
        if verdict.isPerfect { return "Perfect" }
        if verdict.matched == verdict.expected { return DisplayFormat.counted(verdict.extra, "extra word", "extra words") }
        return "\(verdict.matched) of \(DisplayFormat.counted(verdict.expected, "word", "words"))"
    }
}
