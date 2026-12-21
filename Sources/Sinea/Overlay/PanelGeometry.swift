import AppKit
import SineaCore

struct PanelGeometry {
    let windowFrame: NSRect
    let layout: KeyboardLayout

    static func windowFrame(for layout: KeyboardLayout, in visibleFrame: NSRect) -> NSRect {
        let width = Metrics.windowWidth(layout)
        return NSRect(x: (visibleFrame.midX - width / 2).rounded(), y: visibleFrame.minY, width: width, height: visibleFrame.height)
    }

    func pillFrame(isHovered: Bool, lift: CGFloat) -> NSRect {
        let area = isHovered ? Metrics.pillHoveredArea : Metrics.pillHoverArea
        return NSRect(x: windowFrame.midX - area.width / 2, y: windowFrame.minY + lift, width: area.width, height: area.height)
    }

    func panelFrame(draftHeight: CGFloat, lift: CGFloat) -> NSRect {
        let size = Metrics.panelSize(layout, draftHeight: draftHeight)
        let height = size.height + Metrics.islandGap + Metrics.pillSlotHeight
        return NSRect(
            x: windowFrame.midX - size.width / 2, y: windowFrame.minY + Metrics.screenMargin + lift, width: size.width, height: height)
    }

    func keyboardHome(lift: CGFloat) -> NSPoint {
        let keyboardTop = windowFrame.minY + lift + Metrics.screenMargin + Metrics.panelPadding + Metrics.keyboardSize(layout).height
        return NSPoint(x: windowFrame.midX, y: keyboardTop - Metrics.keyPitch * 1.5)
    }
}
