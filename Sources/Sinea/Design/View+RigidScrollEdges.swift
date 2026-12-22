import SwiftUI

extension View {
    func rigidScrollEdges() -> some View {
        background(RigidScrollEdges())
    }
}

private struct RigidScrollEdges: NSViewRepresentable {
    func makeNSView(context: Context) -> RigidScrollEdgesView {
        RigidScrollEdgesView()
    }

    func updateNSView(_ view: RigidScrollEdgesView, context: Context) {}
}
