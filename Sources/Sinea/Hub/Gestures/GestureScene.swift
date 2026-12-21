import SwiftUI

struct GestureScene: View {
    static let stripHeight: CGFloat = 48
    static let size = CGSize(width: TrackpadLayout.stage.width, height: TrackpadLayout.stage.height + stripHeight)

    let choreography: GestureChoreography
    let time: Double?

    init(demo: GestureDemo, time: Double?) {
        choreography = GestureChoreography(demo: demo)
        self.time = time
    }

    var body: some View {
        let frame = time.map(choreography.frame) ?? choreography.restingFrame
        VStack(spacing: 0) {
            Canvas { context, _ in
                GestureCanvas.draw(frame, of: choreography, in: &context)
            }
            .frame(width: TrackpadLayout.stage.width, height: TrackpadLayout.stage.height)
            EffectStrip(demo: choreography.demo, frame: frame, opacity: time.map(choreography.stripOpacity) ?? 1)
                .frame(height: Self.stripHeight, alignment: .top)
        }
        .frame(width: Self.size.width, height: Self.size.height)
        .preference(key: GesturePhaseKey.self, value: GesturePhase(frame))
    }
}
