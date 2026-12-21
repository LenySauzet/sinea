enum TrackpadVerdict: Equatable {
    case waiting
    case works
    case conflict(TrackpadConflict)
    case shortcutOnly
    case noTrackpad
    case unavailable

    init(contacts: CapabilityStatus, opensWithSwipe: Bool, conflict: TrackpadConflict?, hasSwiped: Bool) {
        switch contacts {
        case .notApplicable: self = .noTrackpad
        case .denied: self = .unavailable
        case .granted, .unknown:
            if !opensWithSwipe {
                self = .shortcutOnly
            } else if let conflict {
                self = .conflict(conflict)
            } else {
                self = hasSwiped ? .works : .waiting
            }
        }
    }

    func allowsContinue(hasSwiped: Bool, hasAddressedConflict: Bool) -> Bool {
        switch self {
        case .waiting: false
        case .conflict: hasSwiped || hasAddressedConflict
        case .works, .shortcutOnly, .noTrackpad, .unavailable: true
        }
    }
}
