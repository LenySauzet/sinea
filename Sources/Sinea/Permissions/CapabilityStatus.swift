enum CapabilityStatus: Equatable {
    case granted
    case denied(reason: String)
    case unknown
    case notApplicable(reason: String)

    var isGranted: Bool {
        self == .granted
    }

    var reason: String? {
        switch self {
        case .denied(let reason), .notApplicable(let reason): reason
        case .granted, .unknown: nil
        }
    }
}
