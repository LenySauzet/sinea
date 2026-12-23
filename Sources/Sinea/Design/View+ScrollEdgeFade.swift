import SwiftUI

extension View {
    func scrollEdgeFade(_ length: CGFloat = Metrics.scrollFade) -> some View {
        modifier(ScrollEdgeFade(length: length))
    }
}

private struct ScrollEdgeFade: ViewModifier {
    let length: CGFloat
    @State private var hidden = HiddenEdges(top: false, bottom: false)

    func body(content: Content) -> some View {
        content
            .onScrollGeometryChange(for: HiddenEdges.self, of: HiddenEdges.init) { _, edges in
                withAnimation(Motion.quick) { hidden = edges }
            }
            .mask {
                VStack(spacing: 0) {
                    edge(fadesTo: .top, isFaded: hidden.top)
                    Rectangle()
                    edge(fadesTo: .bottom, isFaded: hidden.bottom)
                }
            }
    }

    private func edge(fadesTo end: UnitPoint, isFaded: Bool) -> some View {
        ZStack {
            LinearGradient(colors: [.black, .clear], startPoint: end == .top ? .bottom : .top, endPoint: end)
            Rectangle().opacity(isFaded ? 0 : 1)
        }
        .frame(height: length)
    }
}

private nonisolated struct HiddenEdges: Equatable {
    let top: Bool
    let bottom: Bool

    init(top: Bool, bottom: Bool) {
        self.top = top
        self.bottom = bottom
    }

    init(_ geometry: ScrollGeometry) {
        top = geometry.visibleRect.minY > 0.5
        bottom = geometry.visibleRect.maxY < geometry.contentSize.height - 0.5
    }
}
