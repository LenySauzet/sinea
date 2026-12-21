import Foundation

enum SystemSettingsPane: Equatable {
    case accessibility
    case loginItems

    var url: URL? {
        switch self {
        case .accessibility: URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")
        case .loginItems: nil
        }
    }

    func name(on system: OperatingSystemVersion) -> String {
        switch self {
        case .accessibility:
            switch (system.majorVersion, system.minorVersion) {
            case (..<27, _): "Accessibility"
            case (27, ..<3): "Device Control and Data Access"
            default: "System & App Protection Override"
            }
        case .loginItems: "Login Items & Extensions"
        }
    }

    func location(on system: OperatingSystemVersion) -> String {
        switch self {
        case .accessibility: "Privacy & Security › \(name(on: system))"
        case .loginItems: "General › \(name(on: system))"
        }
    }
}
