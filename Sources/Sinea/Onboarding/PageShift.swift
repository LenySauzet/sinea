import SwiftUI

struct PageShift: ViewModifier {
    let offset: CGFloat
    let reduceMotion: Bool

    func body(content: Content) -> some View {
        content
            .opacity(offset == 0 ? 1 : 0)
            .offset(x: reduceMotion ? 0 : offset)
            .blur(radius: reduceMotion || offset == 0 ? 0 : 4)
    }
}

extension AnyTransition {
    static func page(reduceMotion: Bool) -> AnyTransition {
        .asymmetric(
            insertion: .modifier(
                active: PageShift(offset: 12, reduceMotion: reduceMotion), identity: PageShift(offset: 0, reduceMotion: reduceMotion)),
            removal: .modifier(
                active: PageShift(offset: -12, reduceMotion: reduceMotion), identity: PageShift(offset: 0, reduceMotion: reduceMotion))
        )
    }
}
