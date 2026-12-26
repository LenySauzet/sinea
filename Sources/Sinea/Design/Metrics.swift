import CoreGraphics
import SineaCore

nonisolated enum Metrics {
    static let keyPitch: CGFloat = 40
    static let tooltipMargin: CGFloat = 8
    static let keyGap: CGFloat = 5
    static let keyRadius: CGFloat = 9

    static let scrollFade: CGFloat = 24

    static let panelPadding: CGFloat = 10
    static let panelRadius: CGFloat = 24
    static let suggestionHeight: CGFloat = 32

    static let draftFontSize: CGFloat = 15
    static let draftSpaceWidth: CGFloat = 4.2
    static let draftLineHeight: CGFloat = 21
    static let draftVerticalPadding: CGFloat = 5
    static let draftMinimumHeight = draftLineHeight + draftVerticalPadding * 2

    static let pillSlotHeight: CGFloat = 28
    static let pillRestingSize = CGSize(width: 38, height: 7)
    static let pillInset: CGFloat = 5.5
    static let pillLabelInset: CGFloat = 11
    static let pillHoverArea = CGSize(width: 120, height: 26)
    static let pillHoveredArea = CGSize(width: 190, height: 40)
    static let pillMargin: CGFloat = 2
    static let islandGap: CGFloat = 8
    static let islandOverhang: CGFloat = 80

    static let edgeMargin: CGFloat = 12
    static let screenMargin: CGFloat = 10

    static func keyboardSize(_ layout: KeyboardLayout) -> CGSize {
        CGSize(width: CGFloat(layout.size.x) * keyPitch, height: CGFloat(layout.size.y) * keyPitch)
    }

    static func panelSize(_ layout: KeyboardLayout, draftHeight: CGFloat) -> CGSize {
        let keyboard = keyboardSize(layout)
        return CGSize(
            width: keyboard.width + panelPadding * 2,
            height: panelPadding + draftHeight + suggestionHeight + keyboard.height + panelPadding
        )
    }

    static func windowWidth(_ layout: KeyboardLayout) -> CGFloat {
        panelSize(layout, draftHeight: 0).width + (edgeMargin + islandOverhang) * 2
    }

    static func draftMaximumHeight(_ layout: KeyboardLayout, windowHeight: CGFloat) -> CGFloat {
        let chrome = screenMargin + panelSize(layout, draftHeight: 0).height + islandGap + pillSlotHeight + edgeMargin
        return max(windowHeight - chrome, draftMinimumHeight)
    }
}
