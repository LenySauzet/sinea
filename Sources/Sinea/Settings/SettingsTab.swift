enum SettingsTab: String, CaseIterable, Identifiable {
    case general
    case writing
    case trackpad
    case permissions
    case privacy
    case about

    static let groups: [(title: String, tabs: [SettingsTab])] = [
        ("Settings", [.general, .writing, .trackpad]),
        ("Data", [.permissions, .privacy]),
    ]

    var id: Self { self }

    var title: String {
        switch self {
        case .general: "General"
        case .writing: "Writing"
        case .trackpad: "Trackpad"
        case .permissions: "Permissions"
        case .privacy: "Privacy & Data"
        case .about: "About"
        }
    }

    var symbol: String {
        switch self {
        case .general: Symbol.general
        case .writing: Symbol.writing
        case .trackpad: Symbol.trackpad
        case .permissions: Symbol.permissions
        case .privacy: Symbol.privacy
        case .about: Symbol.about
        }
    }

    var previous: SettingsTab? {
        Self.allCases.firstIndex(of: self).flatMap { $0 > 0 ? Self.allCases[$0 - 1] : nil }
    }

    var next: SettingsTab? {
        Self.allCases.firstIndex(of: self).flatMap { $0 + 1 < Self.allCases.count ? Self.allCases[$0 + 1] : nil }
    }
}
