import SwiftUI

struct Disclosure: ViewModifier {
    let progress: Double

    func body(content: Content) -> some View {
        content
            .offset(y: 6 * (1 - progress))
            .blur(radius: 5 * (1 - progress))
            .opacity(progress)
    }
}
