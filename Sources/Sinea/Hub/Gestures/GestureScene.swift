import SwiftUI

struct GestureScene: View {
    static let size = StageLayout.size

    let choreography: GestureChoreography
    let time: Double?

    init(demo: GestureDemo, time: Double?) {
        choreography = GestureChoreography(demo: demo)
        self.time = time
    }

    var body: some View {
        let frame = time.map(choreography.frame) ?? choreography.restingFrame
        let reset = time.map(choreography.resetOpacity) ?? 1
        let demo = choreography.demo
        let panel = choreography.layout.panel
        ZStack(alignment: .topLeading) {
            Canvas { context, _ in
                GestureCanvas.drawTouches(frame, of: choreography, in: &context)
            }
            MiniWidget(demo: demo, frame: frame, draftOpacity: demo.opensKeyboard ? 1 : reset)
                .opacity(demo.opensKeyboard ? reset : 1)
                .frame(width: panel.width, height: panel.height)
                .offset(x: panel.minX, y: panel.minY)
            Text(frame.caption)
                .textRole(.captionStrong)
                .foregroundStyle(Palette.Ink.onWellSecondary)
                .fixedSize()
                .opacity(frame.captionOpacity)
                .offset(y: 3 * (1 - frame.captionOpacity))
                .position(choreography.layout.captionCenter)
            Canvas { context, _ in
                GestureCanvas.drawScreen(frame, in: &context)
            }
        }
        .frame(width: Self.size.width, height: Self.size.height)
        .preference(key: GesturePhaseKey.self, value: GesturePhase(frame))
    }
}
