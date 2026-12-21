import Foundation

enum SystemSettingsPane: Equatable {
    case accessibility
    case loginItems
    case appleIntelligence
    case trackpad
    case pointerControl

    var url: URL? {
        switch self {
        case .accessibility: URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")
        case .loginItems: nil
        case .appleIntelligence: URL(string: "x-apple.systempreferences:com.apple.Siri-Settings.extension")
        case .trackpad: URL(string: "x-apple.systempreferences:com.apple.Trackpad-Settings.extension")
        case .pointerControl: URL(string: "x-apple.systempreferences:com.apple.Accessibility-Settings.extension?PointerControl")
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
        case .appleIntelligence: "Apple Intelligence & Siri"
        case .trackpad: "Trackpad"
        case .pointerControl: "Pointer Control"
        }
    }

    func location(on system: OperatingSystemVersion) -> String {
        switch self {
        case .accessibility: "Privacy & Security › \(name(on: system))"
        case .loginItems: "General › \(name(on: system))"
        case .pointerControl: "Accessibility › \(name(on: system))"
        case .appleIntelligence, .trackpad: name(on: system)
        }
    }
}
