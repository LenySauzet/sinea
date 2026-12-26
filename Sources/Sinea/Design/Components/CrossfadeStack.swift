import SwiftUI

struct CrossfadeStack<Key: Hashable, Content: View>: View {
    let key: Key
    @ViewBuilder let content: Content
    @State private var measured: CGFloat = 0
    @State private var pinned: CGFloat?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack(alignment: .top) {
            content
                .fixedSize(horizontal: false, vertical: true)
                .onGeometryChange(for: CGFloat.self) {
                    $0.size.height
                } action: {
                    follow($0)
                }
                .id(key)
                .transition(.crossfade(reduceMotion: reduceMotion))
        }
        .animation(Motion.adaptive(Motion.fadeIn, reduceMotion: reduceMotion), value: key)
        .frame(height: pinned, alignment: .top)
        .clipped()
        .onChange(of: key) { pinned = measured }
    }

    private func follow(_ height: CGFloat) {
        measured = height
        guard pinned != nil else { return }
        withAnimation(Motion.adaptive(Motion.layout, reduceMotion: reduceMotion)) {
            pinned = height
        } completion: {
            if pinned == height { pinned = nil }
        }
    }
}
