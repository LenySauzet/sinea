import SwiftUI

extension View {
    func scrollEdgeFade(_ length: CGFloat = Metrics.scrollFade) -> some View {
        modifier(ScrollEdgeFade(length: length))
    }
}

private struct ScrollEdgeFade: ViewModifier {
    let length: CGFloat
    @State private var hidden = HiddenDepth()
    @State private var visibleFrame = CGRect.infinite
    @State private var isScrolling = false
    @Environment(\.pointerClip) private var outerClip

    func body(content: Content) -> some View {
        content
            .onScrollGeometryChange(for: HiddenDepth.self, of: { HiddenDepth($0, cappedAt: length) }) { _, depth in
                hidden = depth
            }
            .onGeometryChange(for: CGRect.self) {
                $0.frame(in: .global)
            } action: {
                visibleFrame = $0
            }
            .onScrollPhaseChange { _, phase in
                isScrolling = phase.isScrolling
            }
            .environment(\.pointerClip, pointerClip)
            .environment(\.isScrolling, isScrolling)
            .mask {
                VStack(spacing: 0) {
                    edge(fadesTo: .top, strength: strength(hidden.top))
                    Rectangle()
                    edge(fadesTo: .bottom, strength: strength(hidden.bottom))
                }
            }
    }

    private var pointerClip: CGRect {
        var clip = visibleFrame
        clip.origin.y += hidden.insetTop
        clip.size.height = max(clip.height - hidden.insetTop, 0)
        return clip.intersection(outerClip)
    }

    private func strength(_ depth: CGFloat) -> Double {
        let t = min(max(depth / length, 0), 1)
        return t * t * (3 - 2 * t)
    }

    private func edge(fadesTo end: UnitPoint, strength: Double) -> some View {
        ZStack {
            LinearGradient(stops: Self.easedStops, startPoint: end == .top ? .bottom : .top, endPoint: end)
            Rectangle().opacity(1 - strength)
        }
        .frame(height: length)
    }

    private static let easedStops: [Gradient.Stop] = (0...8).map { step in
        let t = Double(step) / 8
        return Gradient.Stop(color: .black.opacity(1 - t * t * (3 - 2 * t)), location: t)
    }
}

private nonisolated struct HiddenDepth: Equatable {
    var top: CGFloat = 0
    var bottom: CGFloat = 0
    var insetTop: CGFloat = 0

    init() {}

    init(_ geometry: ScrollGeometry, cappedAt cap: CGFloat) {
        let visible = geometry.visibleRect
        insetTop = geometry.contentInsets.top
        top = min(max(visible.minY + geometry.contentInsets.top, 0), cap).rounded()
        bottom = min(max(geometry.contentSize.height - visible.maxY + geometry.contentInsets.bottom, 0), cap).rounded()
    }
}
