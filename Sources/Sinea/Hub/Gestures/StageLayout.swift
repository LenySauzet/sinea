import CoreGraphics
import SineaCore

nonisolated struct StageLayout: Sendable {
    static let size = CGSize(width: 460, height: 334)
    static let screenTop: CGFloat = 18
    static let padHeight: CGFloat = 128
    static let padAspect: CGFloat = 0.62
    static let padBottom: CGFloat = 20
    static let padCornerRadius: CGFloat = 16

    let keyboardLayout: KeyboardLayout
    let panel: CGRect
    let keyboard: CGRect
    let pad: CGRect

    init(layout: LayoutID) {
        keyboardLayout = KeyboardLayout.make(layout)
        let panelSize = MiniWidget.panel
        panel = CGRect(x: (Self.size.width - panelSize.width) / 2, y: Self.screenTop, width: panelSize.width, height: panelSize.height)
        let inset = Metrics.panelPadding * MiniWidget.scale
        let keys = MiniWidget.keyboard
        keyboard = CGRect(
            x: panel.minX + inset, y: panel.maxY - inset - keys.height * MiniWidget.scale, width: keys.width * MiniWidget.scale,
            height: keys.height * MiniWidget.scale)
        let padWidth = Self.padHeight / Self.padAspect
        pad = CGRect(
            x: (Self.size.width - padWidth) / 2, y: Self.size.height - Self.padBottom - Self.padHeight, width: padWidth,
            height: Self.padHeight)
    }

    var padCenter: CGPoint { CGPoint(x: pad.midX, y: pad.midY) }

    var keyPitch: CGFloat { Metrics.keyPitch * MiniWidget.scale }

    var captionCenter: CGPoint { CGPoint(x: Self.size.width / 2, y: (panel.maxY + pad.minY) / 2) }

    var pillCenter: CGPoint { CGPoint(x: panel.midX, y: panel.maxY - Metrics.pillRestingSize.height / 2) }

    func keyCenter(_ letter: Character) -> CGPoint? {
        guard let key = keyboardLayout.key(for: letter) else { return nil }
        return CGPoint(x: keyboard.minX + CGFloat(key.center.x) * keyPitch, y: keyboard.minY + CGFloat(key.center.y) * keyPitch)
    }

    func onPad(_ point: CGPoint) -> CGPoint {
        CGPoint(
            x: pad.minX + (point.x - keyboard.minX) / keyboard.width * pad.width,
            y: pad.minY + (point.y - keyboard.minY) / keyboard.height * pad.height)
    }
}
