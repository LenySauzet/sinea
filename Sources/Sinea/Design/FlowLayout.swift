import SwiftUI

nonisolated enum FlowItem {
    case inline(spaced: Bool)
    case lineBreak
}

private nonisolated struct FlowItemKey: LayoutValueKey {
    static let defaultValue = FlowItem.inline(spaced: false)
}

extension View {
    func flowItem(_ item: FlowItem) -> some View {
        layoutValue(key: FlowItemKey.self, value: item)
    }
}

nonisolated struct FlowLayout: Layout {
    private static let roundingTolerance: CGFloat = 0.5

    var spaceWidth: CGFloat
    var lineHeight: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        arrange(subviews, width: proposal.width ?? .infinity).size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let arrangement = arrange(subviews, width: bounds.width)
        for (subview, frame) in zip(subviews, arrangement.frames) {
            subview.place(at: CGPoint(x: bounds.minX + frame.minX, y: bounds.minY + frame.minY), proposal: ProposedViewSize(frame.size))
        }
    }

    private func followingWidth(after index: Int, in subviews: Subviews) -> CGFloat {
        guard index + 1 < subviews.count, case .inline = subviews[index + 1][FlowItemKey.self] else { return 0 }
        return subviews[index + 1].sizeThatFits(.unspecified).width
    }

    private func arrange(_ subviews: Subviews, width: CGFloat) -> (frames: [CGRect], size: CGSize) {
        var frames: [CGRect] = []
        var cursor = CGPoint.zero
        var widest: CGFloat = 0
        var gapTaken = false
        for (index, subview) in subviews.enumerated() {
            switch subview[FlowItemKey.self] {
            case .lineBreak:
                frames.append(CGRect(origin: cursor, size: .zero))
                cursor = CGPoint(x: 0, y: cursor.y + lineHeight)
                gapTaken = false
            case .inline(let spaced):
                let size = subview.sizeThatFits(.unspecified)
                let gap = spaced && cursor.x > 0 && !gapTaken ? spaceWidth : 0
                let carried = size.width == 0 && gap > 0 ? followingWidth(after: index, in: subviews) : 0
                if cursor.x > 0, cursor.x + gap + size.width + carried > width + Self.roundingTolerance {
                    cursor = CGPoint(x: 0, y: cursor.y + lineHeight)
                } else {
                    cursor.x += gap
                }
                frames.append(CGRect(origin: CGPoint(x: cursor.x, y: cursor.y + (lineHeight - size.height) / 2), size: size))
                cursor.x += size.width
                gapTaken = size.width == 0 && (gap > 0 || gapTaken)
                widest = max(widest, cursor.x)
            }
        }
        return (frames, CGSize(width: min(widest, width), height: cursor.y + lineHeight))
    }
}
