import Foundation

enum SettingsTab: String, CaseIterable, Identifiable {
    case general
    case writing
    case trackpad
    case permissions
    case privacy
    case about

    static let storageKey = "settingsTab"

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

    func select(in defaults: UserDefaults = .standard) {
        defaults.set(rawValue, forKey: Self.storageKey)
    }
}
