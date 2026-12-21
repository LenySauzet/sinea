import Foundation

nonisolated enum AppExposeGesture {
    private static let threeFingers = 2

    static var conflictsWithOpeningSwipe: Bool {
        let dock = "com.apple.dock" as CFString
        let isEnabled = CFPreferencesCopyAppValue("showAppExposeGestureEnabled" as CFString, dock) as? Bool
        let vertical = ["com.apple.AppleMultitouchTrackpad", "com.apple.driver.AppleBluetoothMultitouch.trackpad"].lazy
            .compactMap { CFPreferencesCopyAppValue("TrackpadThreeFingerVertSwipeGesture" as CFString, $0 as CFString) as? Int }
            .first
        return conflicts(isEnabled: isEnabled, threeFingerVertical: vertical)
    }

    static func conflicts(isEnabled: Bool?, threeFingerVertical: Int?) -> Bool {
        isEnabled == true && threeFingerVertical == threeFingers
    }
}
