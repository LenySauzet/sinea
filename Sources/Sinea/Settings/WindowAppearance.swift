import AppKit
import SwiftUI

struct WindowAppearance: NSViewRepresentable {
    let appearance: Appearance

    func makeNSView(context: Context) -> Anchor {
        Anchor()
    }

    func updateNSView(_ anchor: Anchor, context: Context) {
        anchor.target = appearance.windowAppearance
        anchor.apply()
    }

    final class Anchor: NSView {
        var target: NSAppearance?

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            apply()
        }

        override func hitTest(_ point: NSPoint) -> NSView? {
            nil
        }

        func apply() {
            window?.appearance = target
        }
    }
}
