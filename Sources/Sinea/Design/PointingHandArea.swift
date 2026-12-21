import AppKit
import SwiftUI

struct PointingHandArea: NSViewRepresentable {
    func makeNSView(context: Context) -> PointingHandView {
        PointingHandView()
    }

    func updateNSView(_ view: PointingHandView, context: Context) {
        view.window?.invalidateCursorRects(for: view)
    }
}
