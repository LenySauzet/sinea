import SwiftUI

struct GestureScene: View {
    static let stripHeight = MiniWidget.panel.height + 24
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
                .frame(height: Self.stripHeight)
        }
        .background(alignment: .top) {
            EllipticalGradient(
                colors: [Color(hex: 0x262338).opacity(0.75), Color(hex: 0x262338).opacity(0)], center: .top, startRadiusFraction: 0,
                endRadiusFraction: 0.62
            )
            .frame(width: Self.size.width * 1.3, height: Self.size.height * 1.1)
        }
        .frame(width: Self.size.width, height: Self.size.height)
        .preference(key: GesturePhaseKey.self, value: GesturePhase(frame))
    }
}
