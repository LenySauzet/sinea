import SwiftUI

struct ExampleBeats: View {
    let current: ExampleBeat?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(alignment: .leading, spacing: Space.s) {
            ForEach(ExampleBeat.allCases) { beat in
                HStack(spacing: Space.s) {
                    Text(beat.number, format: .number)
                        .font(.system(size: 11, weight: .semibold).monospacedDigit())
                        .frame(width: 20, height: 20)
                        .background(Circle().fill(beat == current ? Palette.Signal.accent : .white.opacity(0.1)))
                        .foregroundStyle(.white)
                    Text(beat.title)
                        .textRole(.callout)
                        .fixedSize(horizontal: false, vertical: true)
                        .foregroundStyle(.white.opacity(beat == current ? 1 : 0.55))
                }
            }
        }
        .frame(width: 250, alignment: .leading)
        .animation(Motion.adaptive(Motion.state, reduceMotion: reduceMotion), value: current)
        .accessibilityElement(children: .combine)
    }
}
