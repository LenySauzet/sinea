enum Capability: String, CaseIterable, Identifiable {
    case pasting
    case selectionImport
    case pointerControl
    case trackpadContacts
    case cleanUp
    case wholeSentenceModel
    case loginItem

    var id: Self { self }

    var title: String {
        switch self {
        case .pasting: "Typing into apps"
        case .selectionImport: "Reading the selection"
        case .pointerControl: "Holding the pointer"
        case .trackpadContacts: "Trackpad gestures"
        case .cleanUp: "Apple Intelligence"
        case .wholeSentenceModel: "Whole-sentence model"
        case .loginItem: "Open at login"
        }
    }

    var pane: SystemSettingsPane? {
        switch self {
        case .pasting, .selectionImport, .pointerControl: .accessibility
        case .loginItem: .loginItems
        case .trackpadContacts, .cleanUp, .wholeSentenceModel: nil
        }
    }

    var hasSystemPrompt: Bool {
        switch self {
        case .pasting, .selectionImport, .pointerControl: true
        case .trackpadContacts, .cleanUp, .wholeSentenceModel, .loginItem: false
        }
    }

    var problem: String {
        switch self {
        case .pasting: "Sinea can’t type into apps"
        case .trackpadContacts: "Trackpad gestures aren’t available"
        case .wholeSentenceModel: "Whole sentences aren’t available"
        default: "\(title) is unavailable"
        }
    }
}
