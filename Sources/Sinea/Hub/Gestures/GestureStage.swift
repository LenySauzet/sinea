import SwiftUI

struct GestureStage: View {
    let gesture: GestureDemo
    let isPlaying: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var pass: Date?

    var body: some View {
        GeometryReader { proxy in
            let scale = min(proxy.size.width / GestureScene.size.width, proxy.size.height / GestureScene.size.height)
            ZStack {
                GesturePlayer(demo: gesture, isPlaying: reduceMotion ? pass != nil : isPlaying, loops: !reduceMotion)
                    .id(gesture)
                    .transition(.opacity)
            }
            .animation(.easeOut(duration: 0.2), value: gesture)
            .animation(.easeInOut(duration: 0.2), value: pass)
            .frame(width: GestureScene.size.width, height: GestureScene.size.height)
            .scaleEffect(scale)
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .accessibilityHidden(true)
        .background {
            StageSpotlight().background(Palette.Surface.well)
        }
        .overlay(alignment: .topTrailing) {
            if reduceMotion, isPlaying {
                Button("Play", systemImage: "play.fill") { pass = .now }
                    .labelStyle(.iconOnly)
                    .buttonStyle(.icon(.onArt))
                    .help("Play the demo once")
                    .padding(8)
                    .disabled(pass != nil)
            }
        }
        .task(id: pass) {
            guard pass != nil else { return }
            try? await Task.sleep(for: .seconds(gesture.loopDuration))
            pass = nil
        }
        .environment(\.colorScheme, .dark)
    }
}
