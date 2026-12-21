import SwiftUI

struct Caret: View {
    static let width: CGFloat = 3

    let height: CGFloat
    var ghost: Double?

    var body: some View {
        Color.clear
            .frame(width: 0, height: height)
            .background {
                GeometryReader { proxy in
                    Color.clear.preference(key: CaretFrameKey.self, value: proxy.frame(in: .draftText))
                }
            }
            .overlay(alignment: .leading) {
                let bar = Capsule()
                    .fill(Palette.caret)
                    .frame(width: Self.width - 0.5, height: height)
                    .shadow(color: Palette.caret.opacity(0.7), radius: 3)
                    .offset(x: -1.25)
                if let ghost {
                    bar.opacity(ghost)
                } else {
                    bar.keyframeAnimator(initialValue: 1.0, repeating: true) { content, opacity in
                        content.opacity(opacity)
                    } keyframes: { _ in
                        KeyframeTrack {
                            LinearKeyframe(1, duration: 0.55)
                            CubicKeyframe(0.1, duration: 0.4)
                            LinearKeyframe(0.1, duration: 0.06)
                            CubicKeyframe(1, duration: 0.09)
                        }
                    }
                }
            }
    }
}

struct CaretFrameKey: PreferenceKey {
    static let defaultValue: CGRect? = nil

    static func reduce(value: inout CGRect?, nextValue: () -> CGRect?) {
        value = value ?? nextValue()
    }
}

nonisolated extension CoordinateSpaceProtocol where Self == NamedCoordinateSpace {
    static var draftText: NamedCoordinateSpace { .named("draft-text") }
}
