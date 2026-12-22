import SwiftUI

struct SilkStage: NSViewRepresentable {
    let depth: Double
    let isMoving: Bool
    let reducesMotion: Bool

    func makeNSView(context: Context) -> SilkStageView {
        let view = SilkStageView()
        update(view)
        return view
    }

    func updateNSView(_ view: SilkStageView, context: Context) {
        update(view)
    }

    private func update(_ view: SilkStageView) {
        view.reducesMotion = reducesMotion
        view.depth = depth
        view.isMoving = isMoving
    }
}
