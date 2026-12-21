import SwiftUI

struct PageEntrance: ViewModifier {
    static let staggeredBlocks = 4

    let order: Int
    @State private var hasEntered = false
    @Environment(\.animatesPageEntrance) private var animates
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        let shown = hasEntered || !animates
        content
            .opacity(shown ? 1 : 0)
            .offset(y: shown || reduceMotion ? 0 : 8)
            .blur(radius: shown || reduceMotion ? 0 : 3)
            .onAppear {
                guard !hasEntered else { return }
                guard animates else {
                    hasEntered = true
                    return
                }
                let delay = Double(min(order, Self.staggeredBlocks - 1)) * Motion.pageStagger
                withAnimation(reduceMotion ? Motion.reduced : Motion.pageIn.delay(delay)) { hasEntered = true }
            }
    }
}
