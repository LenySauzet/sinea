enum PermissionState: Equatable {
    case notAllowed
    case waiting
    case granted
    case stillDenied

    init(of capability: Capability, in center: PermissionCenter) {
        if center.status(of: capability).isGranted {
            self = .granted
        } else if center.watched.contains(capability) {
            self = .waiting
        } else if center.hasAsked(capability) {
            self = .stillDenied
        } else {
            self = .notAllowed
        }
    }
}
