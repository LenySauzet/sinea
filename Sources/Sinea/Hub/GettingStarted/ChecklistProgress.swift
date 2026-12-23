import SwiftUI

struct ChecklistProgress: View {
    let fraction: Double
    let isComplete: Bool
    @State private var sheen: Double = -0.9
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            ZStack(alignment: .leading) {
                Capsule(style: .continuous).fill(Palette.Line.separator)
                Capsule(style: .continuous)
                    .fill(Palette.Signal.accent)
                    .frame(width: fraction > 0 ? max(width * fraction, 3) : 0)
                    .overlay {
                        LinearGradient(colors: [.clear, .white.opacity(0.75), .clear], startPoint: .leading, endPoint: .trailing)
                            .frame(width: width * 0.4)
                            .offset(x: width * sheen)
                            .opacity(isComplete && !reduceMotion ? 1 : 0)
                    }
                    .clipShape(Capsule(style: .continuous))
            }
        }
        .frame(height: 3)
        .animation(Motion.adaptive(Motion.checklistProgress, reduceMotion: reduceMotion), value: fraction)
        .onAppear { if isComplete { shine() } }
        .onChange(of: isComplete) { _, complete in if complete { shine() } }
        .accessibilityHidden(true)
    }

    private func shine() {
        guard !reduceMotion else { return }
        sheen = -0.9
        withAnimation(Motion.checklistSheen) { sheen = 0.9 }
    }
}
