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
                    edge(fadesTo: .top, height: min(hidden.top, length))
                    Rectangle()
                    edge(fadesTo: .bottom, height: min(hidden.bottom, length))
                }
            }
    }

    private func edge(fadesTo end: UnitPoint, height: CGFloat) -> some View {
        LinearGradient(stops: Self.easedStops, startPoint: end == .top ? .bottom : .top, endPoint: end)
            .frame(height: height)
    }

    private static let easedStops: [Gradient.Stop] = (0...8).map { step in
        let t = Double(step) / 8
        return Gradient.Stop(color: .black.opacity(1 - t * t * (3 - 2 * t)), location: t)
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
