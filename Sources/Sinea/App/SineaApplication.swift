import AppKit

@objc(SineaApplication)
final class SineaApplication: NSApplication {
    override func sendEvent(_ event: NSEvent) {
        RigidScrollEdgesView.lockEdges(around: event)
        super.sendEvent(event)
        RigidScrollEdgesView.lockEdges(around: event)
        PointerWindow.reassertPointingHand(after: event)
    }
}
