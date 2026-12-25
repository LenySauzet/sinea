import SwiftUI

nonisolated struct HubPopoverLayout: Layout {
    let anchor: CGRect
    let alignment: HorizontalAlignment

    static func frame(of size: CGSize, under anchor: CGRect, alignment: HorizontalAlignment, in bounds: CGRect) -> CGRect {
        let x =
            switch alignment {
            case .leading: anchor.minX
            case .trailing: anchor.maxX - size.width
            default: anchor.midX - size.width / 2
            }
        let lowest = bounds.minX + Metrics.Popover.margin
        let highest = max(lowest, bounds.maxX - Metrics.Popover.margin - size.width)
        return CGRect(origin: CGPoint(x: min(max(x, lowest), highest), y: anchor.maxY + Metrics.Popover.gap), size: size)
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        proposal.replacingUnspecifiedDimensions()
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            let local = CGRect(origin: .zero, size: bounds.size)
            let frame = Self.frame(of: size, under: anchor, alignment: alignment, in: local)
            subview.place(
                at: CGPoint(x: bounds.minX + frame.minX, y: bounds.minY + frame.minY), proposal: ProposedViewSize(size))
        }
    }
}
