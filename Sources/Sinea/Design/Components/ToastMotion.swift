import SwiftUI

struct ToastMotion: ViewModifier {
    let progress: Double
    var rise: CGFloat = 0
    var scale: Double = 1
    var blur: Double = 0

    func body(content: Content) -> some View {
        content
            .offset(y: rise * (1 - progress))
            .scaleEffect(scale + (1 - scale) * progress)
            .blur(radius: blur * (1 - progress))
            .opacity(progress)
    }
}
