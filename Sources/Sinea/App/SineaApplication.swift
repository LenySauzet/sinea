import AppKit

@objc(SineaApplication)
final class SineaApplication: NSApplication {
    override func sendEvent(_ event: NSEvent) {
        RigidScrollEdgesView.lockEdges(before: event)
        super.sendEvent(event)
        PointerWindow.reassertPointingHand(after: event)
    }
}
