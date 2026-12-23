import SwiftUI

extension View {
    func scrollEdgeFade(_ length: CGFloat = Metrics.scrollFade) -> some View {
        modifier(ScrollEdgeFade(length: length))
    }
}

private struct ScrollEdgeFade: ViewModifier {
    let length: CGFloat
    @State private var hidden = HiddenDepth(top: 0, bottom: 0)

    func body(content: Content) -> some View {
        content
            .onScrollGeometryChange(for: HiddenDepth.self, of: HiddenDepth.init) { _, depth in
                hidden = depth
            }
            .mask {
                VStack(spacing: 0) {
                    edge(fadesTo: .top, strength: hidden.top / length)
                    Rectangle()
                    edge(fadesTo: .bottom, strength: hidden.bottom / length)
                }
            }
    }

    private func edge(fadesTo end: UnitPoint, strength: CGFloat) -> some View {
        ZStack {
            LinearGradient(colors: [.black, .clear], startPoint: end == .top ? .bottom : .top, endPoint: end)
            Rectangle().opacity(1 - min(max(strength, 0), 1))
        }
        .frame(height: length)
    }
}

private nonisolated struct HiddenDepth: Equatable {
    let top: CGFloat
    let bottom: CGFloat

    init(top: CGFloat, bottom: CGFloat) {
        self.top = top
        self.bottom = bottom
    }

    init(_ geometry: ScrollGeometry) {
        top = max(geometry.visibleRect.minY, 0).rounded()
        bottom = max(geometry.contentSize.height - geometry.visibleRect.maxY, 0).rounded()
    }
}
