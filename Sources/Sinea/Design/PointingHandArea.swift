import SwiftUI

struct PointingHandArea: NSViewRepresentable {
    func makeNSView(context: Context) -> PointingHandView {
        PointingHandView()
    }

    func updateNSView(_ view: PointingHandView, context: Context) {}
}
