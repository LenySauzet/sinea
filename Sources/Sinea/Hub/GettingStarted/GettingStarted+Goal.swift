extension GettingStarted {
    enum Goal: String, CaseIterable, Identifiable {
        case openWithSwipe
        case traceWord
        case sendText
        case fixWithGesture
        case traceSentence
        case addWord
        case createSnippet

        enum Destination: Equatable {
            case keyboard
            case section(HubSection)
            case adding(HubSection)
            case gesture(GestureDemo)
        }

        var id: Self { self }

        var title: String {
            switch self {
            case .openWithSwipe: "Open with 3 fingers"
            case .traceWord: "Trace a word"
            case .sendText: "Send your text"
            case .fixWithGesture: "Fix a mistake"
            case .traceSentence: "Trace a sentence"
            case .addWord: "Add a word"
            case .createSnippet: "Create a snippet"
            }
        }

        var hint: String {
            switch self {
            case .openWithSwipe: "Swipe up with three fingers, anywhere"
            case .traceWord: "Slide across the letters, then lift"
            case .sendText: "Swipe up with two fingers to send"
            case .fixWithGesture: "Tap with two fingers to erase a letter"
            case .traceSentence: "Keep your finger down across every word"
            case .addWord: "Teach Sinea a name or a term"
            case .createSnippet: "Trace a short word, send a long text"
            }
        }

        var destination: Destination {
            switch self {
            case .openWithSwipe: .gesture(.openAnywhere)
            case .traceWord: .keyboard
            case .sendText: .gesture(.send)
            case .fixWithGesture: .gesture(.deleteLetter)
            case .traceSentence: .gesture(.sentence)
            case .addWord: .adding(.dictionary)
            case .createSnippet: .adding(.snippets)
            }
        }
    }
}
