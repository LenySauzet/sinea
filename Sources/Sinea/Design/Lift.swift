import SwiftUI

struct Lift: ViewModifier {
    let progress: Double

    func body(content: Content) -> some View {
        content
            .offset(y: -Metrics.draftLineHeight * 1.2 * (1 - progress))
            .blur(radius: 6 * (1 - progress))
            .opacity(progress)
    }
}
