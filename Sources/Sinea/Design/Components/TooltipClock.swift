import Foundation

enum TooltipClock {
    private static var visible = 0
    private static var lastHidden = Date.distantPast

    static var skipsDelay: Bool {
        visible > 0 || Date.now.timeIntervalSince(lastHidden) < Motion.tooltipSkip
    }

    static func didShow() {
        visible += 1
    }

    static func didHide() {
        visible = max(0, visible - 1)
        lastHidden = .now
    }
}
