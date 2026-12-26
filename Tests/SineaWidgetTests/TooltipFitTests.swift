import AppKit
import SwiftUI
import Testing

@testable import Sinea

@Suite(.serialized)
struct TooltipFitTests {
    @Observable final class Hover {
        var interaction: Interaction?
    }

    struct Stage: View {
        let hover: Hover
        let width: CGFloat

        var body: some View {
            HStack {
                Spacer()
                Color.gray.frame(width: 24, height: 24)
                    .richTooltip("Notifications · 5 unread", alignment: .bottom)
                    .environment(\.pinnedInteraction, hover.interaction)
            }
            .frame(width: width, height: 120, alignment: .top)
        }
    }

    @Test func aTooltipNearTheRightEdgeStaysInsideTheWindowAndStill() async {
        _ = NSApplication.shared
        let width: CGFloat = 300
        let hover = Hover()
        let content = Stage(hover: hover, width: width).modifier(TooltipBounds())
        let view = NSHostingView(rootView: content)
        let window = NSWindow(
            contentRect: NSRect(x: -9000, y: -9000, width: width, height: 120), styleMask: .borderless, backing: .buffered, defer: false)
        window.contentView = view
        window.orderFrontRegardless()
        try? await Task.sleep(for: .milliseconds(200))
        withAnimation(Motion.tooltipIn) { hover.interaction = .hovered }
        var edges: [CGFloat] = []
        for _ in 0..<6 {
            try? await Task.sleep(for: .milliseconds(150))
            view.layoutSubtreeIfNeeded()
            edges.append(rightmostInk(in: view))
        }
        #expect(edges.allSatisfy { $0 <= width - Metrics.tooltipMargin + 1 })
        #expect(Set(edges).count == 1)
        window.orderOut(nil)
    }

    private func rightmostInk(in view: NSView) -> CGFloat {
        let rep = view.bitmapImageRepForCachingDisplay(in: view.bounds)!
        view.cacheDisplay(in: view.bounds, to: rep)
        let scale = CGFloat(rep.pixelsWide) / view.bounds.width
        for x in stride(from: rep.pixelsWide - 1, through: 0, by: -1) {
            for y in stride(from: Int(40 * scale), to: rep.pixelsHigh, by: 2) where (rep.colorAt(x: x, y: y)?.alphaComponent ?? 0) > 0.5 {
                return CGFloat(x + 1) / scale
            }
        }
        return 0
    }
}
