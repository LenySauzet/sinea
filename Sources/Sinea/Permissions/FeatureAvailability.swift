enum FeatureAvailability: Equatable {
    case available
    case unavailable(reason: String)

    var isAvailable: Bool {
        self == .available
    }

    var reason: String? {
        if case .unavailable(let reason) = self { return reason }
        return nil
    }
}
