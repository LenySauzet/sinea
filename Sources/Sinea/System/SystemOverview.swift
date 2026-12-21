import AppKit

enum SystemOverview {
    private static let dockIdentifier = "com.apple.dock"

    static var isShowing: Bool {
        guard let dock = NSRunningApplication.runningApplications(withBundleIdentifier: dockIdentifier).first?.processIdentifier else {
            return false
        }
        let windows = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID) as? [[String: Any]] ?? []
        let screens = NSScreen.screens.map(\.frame.size)
        return windows.contains { window in
            guard window[kCGWindowOwnerPID as String] as? pid_t == dock,
                let bounds = window[kCGWindowBounds as String] as? NSDictionary,
                let frame = CGRect(dictionaryRepresentation: bounds)
            else { return false }
            return screens.contains { abs($0.width - frame.width) < 2 && abs($0.height - frame.height) < 2 }
        }
    }
}
