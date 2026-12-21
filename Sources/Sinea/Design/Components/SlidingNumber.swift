import SwiftUI

struct SlidingNumber: ViewModifier {
    let value: Double
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .monospacedDigit()
            .contentTransition(reduceMotion ? .opacity : .numericText(value: value))
            .animation(Motion.adaptive(Motion.count, reduceMotion: reduceMotion), value: value)
    }
}
