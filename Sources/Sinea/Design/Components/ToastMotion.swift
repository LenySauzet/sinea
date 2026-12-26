import SwiftUI

struct ToastMotion: ViewModifier {
    let progress: Double
    let rise: CGFloat

    func body(content: Content) -> some View {
        content
            .offset(y: rise * (1 - progress))
            .opacity(progress)
    }
}
