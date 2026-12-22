nonisolated enum TrackpadMotion: CaseIterable, Sendable {
    case twoFingerTap
    case threeFingerTap
    case threeFingerHold
    case twoFingerClick
    case twoFingerSwipeLeft
    case twoFingerSwipeRight

    var phrase: String {
        switch self {
        case .twoFingerTap: "tap with two fingers"
        case .threeFingerTap: "tap with three fingers"
        case .threeFingerHold: "hold three fingers down"
        case .twoFingerClick: "click with two fingers"
        case .twoFingerSwipeLeft: "swipe left with two fingers"
        case .twoFingerSwipeRight: "swipe right with two fingers"
        }
    }

    var continuesAction: Bool {
        self == .threeFingerHold
    }

    var isTap: Bool {
        switch self {
        case .twoFingerTap, .threeFingerTap, .threeFingerHold, .twoFingerClick: true
        case .twoFingerSwipeLeft, .twoFingerSwipeRight: false
        }
    }
}
