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

    var purpose: String {
        switch self {
        case .pasting: "Sinea types your text into the app you are using by pasting it with ⌘V."
        case .selectionImport: "Text selected in the app when you open Sinea is brought in, so you can rewrite it."
        case .pointerControl:
            "The pointer stays still while two fingers move the cursor, and a closing swipe does not scroll the app behind."
        case .trackpadContacts:
            "Sinea reads finger contacts to open with three fingers, tap to edit and rest two fingers to move the cursor."
        case .cleanUp: "Fixes punctuation, accents, hesitations and repetitions on your Mac before inserting."
        case .wholeSentenceModel: "Lets you trace a whole French sentence in one stroke."
        case .loginItem: "Sinea is ready as soon as you log in."
        }
    }

    var withoutIt: String {
        switch self {
        case .pasting: "The text is copied to the clipboard and you paste it yourself."
        case .selectionImport: "Sinea opens with your unsent draft instead of the selected text."
        case .pointerControl: "The pointer can drift while you place the cursor, and closing with a swipe can scroll the app behind."
        case .trackpadContacts: "Open Sinea with the shortcut or the pill, and click keys instead of tapping."
        case .cleanUp: "Your text is inserted exactly as traced."
        case .wholeSentenceModel: "Trace one word at a time."
        case .loginItem: "Open Sinea yourself after logging in."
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
        case .trackpadContacts: "Trackpad gestures are unavailable"
        case .wholeSentenceModel: "Whole sentences are unavailable"
        default: "\(title) is unavailable"
        }
    }

    var fallbackNotice: String {
        "Copied · \(title) is not allowed"
    }
}
