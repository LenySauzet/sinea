import SwiftUI

struct ExampleBeats: View {
    let current: ExampleBeat?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        HStack(alignment: .top, spacing: Space.l) {
            ForEach(ExampleBeat.allCases) { beat in
                VStack(spacing: Space.s) {
                    Text(beat.number, format: .number)
                        .font(.system(size: 11, weight: .semibold).monospacedDigit())
                        .frame(width: 22, height: 22)
                        .background(Circle().fill(beat == current ? Palette.Signal.accent : .white.opacity(0.1)))
                        .foregroundStyle(.white)
                    Text(beat.title)
                        .textRole(.callout)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .foregroundStyle(.white.opacity(beat == current ? 1 : 0.55))
                }
                .frame(width: 170)
            }
        }
        .animation(Motion.adaptive(Motion.state, reduceMotion: reduceMotion), value: current)
        .accessibilityElement(children: .combine)
    }
}
