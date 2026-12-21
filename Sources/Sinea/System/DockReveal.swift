import AppKit
import ApplicationServices

@MainActor
final class DockReveal: NSObject {
    private static let watchedBand: CGFloat = 160
    private static let quietFrames = 120

    var onChange: ((CGFloat) -> Void)?
    private(set) var lift: CGFloat = 0
    private var list: AXUIElement?
    private var link: CADisplayLink?
    private var watched: NSScreen?
    private var quiet = 0

    func pointerMoved(to location: NSPoint, on screen: NSScreen?) {
        guard link == nil, let screen, location.y - screen.frame.minY < Self.watchedBand else { return }
        watched = screen
        quiet = 0
        let link = screen.displayLink(target: self, selector: #selector(step))
        link.add(to: .main, forMode: .common)
        self.link = link
    }

    private func stop() {
        link?.invalidate()
        link = nil
        update(0)
    }

    @objc private func step(_ link: CADisplayLink) {
        guard let screen = watched else { return stop() }
        let lift = measure(on: screen)
        update(lift)
        let isNear = NSEvent.mouseLocation.y - screen.frame.minY < Self.watchedBand
        quiet = lift > 0 || isNear ? 0 : quiet + 1
        if quiet >= Self.quietFrames {
            link.invalidate()
            self.link = nil
        }
    }

    private func update(_ value: CGFloat) {
        let rounded = value.rounded()
        guard rounded != lift else { return }
        lift = rounded
        onChange?(rounded)
    }

    private func measure(on screen: NSScreen) -> CGFloat {
        guard let frame = dockFrame(), let primary = NSScreen.screens.first else { return 0 }
        let rect = NSRect(x: frame.minX, y: primary.frame.maxY - frame.maxY, width: frame.width, height: frame.height)
        guard rect.width > rect.height, rect.intersects(screen.frame) else { return 0 }
        return max(0, rect.maxY - screen.visibleFrame.minY)
    }

    private func dockFrame() -> CGRect? {
        guard let list = list ?? findList() else { return nil }
        var position: CFTypeRef?
        var size: CFTypeRef?
        guard
            AXUIElementCopyAttributeValue(list, kAXPositionAttribute as CFString, &position) == .success,
            AXUIElementCopyAttributeValue(list, kAXSizeAttribute as CFString, &size) == .success,
            let position, let size, CFGetTypeID(position) == AXValueGetTypeID(), CFGetTypeID(size) == AXValueGetTypeID()
        else {
            self.list = nil
            return nil
        }
        var origin = CGPoint.zero
        var extent = CGSize.zero
        AXValueGetValue(position as! AXValue, .cgPoint, &origin)
        AXValueGetValue(size as! AXValue, .cgSize, &extent)
        return CGRect(origin: origin, size: extent)
    }

    private func findList() -> AXUIElement? {
        guard let dock = NSRunningApplication.runningApplications(withBundleIdentifier: "com.apple.dock").first else { return nil }
        var children: CFTypeRef?
        let app = AXUIElementCreateApplication(dock.processIdentifier)
        guard AXUIElementCopyAttributeValue(app, kAXChildrenAttribute as CFString, &children) == .success,
            let elements = children as? [AXUIElement]
        else { return nil }
        let found = elements.first { element in
            var role: CFTypeRef?
            AXUIElementCopyAttributeValue(element, kAXRoleAttribute as CFString, &role)
            return role as? String == kAXListRole
        }
        list = found
        return found
    }
}
