import Foundation

nonisolated enum TrackpadConflict: Equatable {
    case appExpose
    case threeFingerDrag

    private static let trackpadDomains = ["com.apple.AppleMultitouchTrackpad", "com.apple.driver.AppleBluetoothMultitouch.trackpad"]
    private static let dockDomain = "com.apple.dock"

    init?(reading value: (_ key: String, _ domain: String) -> Any?) {
        func trackpad(_ key: String) -> Int? {
            for domain in Self.trackpadDomains {
                if let number = value(key, domain) as? NSNumber { return number.intValue }
            }
            return nil
        }
        if trackpad("TrackpadThreeFingerDrag") == 1 {
            self = .threeFingerDrag
            return
        }
        let verticalSwipe = trackpad("TrackpadThreeFingerVertSwipeGesture") ?? 2
        let showsAppExpose = (value("showAppExposeGestureEnabled", Self.dockDomain) as? NSNumber)?.boolValue ?? false
        guard verticalSwipe == 2, showsAppExpose else { return nil }
        self = .appExpose
    }

    static func system() -> TrackpadConflict? {
        for domain in trackpadDomains + [dockDomain] { CFPreferencesAppSynchronize(domain as CFString) }
        return TrackpadConflict { key, domain in CFPreferencesCopyAppValue(key as CFString, domain as CFString) }
    }

    var explanation: String {
        switch self {
        case .appExpose: "macOS also uses a three-finger swipe down for App Exposé. Both will react."
        case .threeFingerDrag: "Three-finger drag is on, so a three-finger swipe down also drags what’s under the pointer."
        }
    }

    var settingsTitle: String {
        switch self {
        case .appExpose: "Open Trackpad Settings"
        case .threeFingerDrag: "Open Pointer Settings"
        }
    }

    var settingsURL: URL {
        switch self {
        case .appExpose: URL(string: "x-apple.systempreferences:com.apple.Trackpad-Settings.extension")!
        case .threeFingerDrag: URL(string: "x-apple.systempreferences:com.apple.Accessibility-Settings.extension?PointerControl")!
        }
    }
}
