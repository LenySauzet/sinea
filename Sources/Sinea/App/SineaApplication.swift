import AppKit

@objc(SineaApplication)
final class SineaApplication: NSApplication {
    override func sendEvent(_ event: NSEvent) {
        guard !RigidScrollEdgesView.pushesPastEdge(event) else { return }
        super.sendEvent(event)
        RigidScrollEdgesView.holdEdges(after: event)
        PointerWindow.reassertPointingHand(after: event)
    }
}
