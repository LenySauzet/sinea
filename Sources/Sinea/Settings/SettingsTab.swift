enum SettingsTab: String, CaseIterable, Identifiable {
    case general
    case writing
    case trackpad
    case permissions
    case privacy
    case license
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
        case .license: "License"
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
        case .license: Symbol.license
        case .about: Symbol.about
        }
    }

    static func shown(license: Bool) -> [SettingsTab] {
        allCases.filter { license || $0 != .license }
    }

    func previous(showingLicense: Bool) -> SettingsTab? {
        let tabs = Self.shown(license: showingLicense)
        return tabs.firstIndex(of: self).flatMap { $0 > 0 ? tabs[$0 - 1] : nil }
    }

    func next(showingLicense: Bool) -> SettingsTab? {
        let tabs = Self.shown(license: showingLicense)
        return tabs.firstIndex(of: self).flatMap { $0 + 1 < tabs.count ? tabs[$0 + 1] : nil }
    }
}
