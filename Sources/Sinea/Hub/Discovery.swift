import SineaCore

enum Discovery: CaseIterable {
    case wholeSentence
    case cursor
    case snippets
    case otherReadings
    case dictionary
    case practice

    static func of(_ day: Day) -> Discovery {
        allCases[(day.ordinal % allCases.count + allCases.count) % allCases.count]
    }

    var headline: String {
        switch self {
        case .wholeSentence: "Trace a whole *sentence.*"
        case .cursor: "Glide the *cursor.*"
        case .snippets: "One word, *a whole address.*"
        case .otherReadings: "Not the word *you meant?*"
        case .dictionary: "Teach Sinea *your words.*"
        case .practice: "Practice makes *fluent.*"
        }
    }

    var message: String {
        switch self {
        case .wholeSentence: "Keep sliding from word to word without lifting, and send a sentence in one stroke."
        case .cursor: "Rest two fingers on the trackpad, then move. Hold the click to select as you go."
        case .snippets: "Give a short word to the text you type all day. Sinea expands it when you send."
        case .otherReadings: "Double-click a word to see what else your trace could be, and pick the right one."
        case .dictionary: "Names, brands, jargon: add a word once, then trace it like any other."
        case .practice: "Trace French sentences in a single stroke and see which words Sinea read. Speed follows."
        }
    }

    var destination: HubSection {
        switch self {
        case .wholeSentence, .cursor, .otherReadings: .gestures
        case .snippets: .snippets
        case .dictionary: .dictionary
        case .practice: .practice
        }
    }

    var actionTitle: String {
        switch destination {
        case .gestures: "See How"
        default: "Open \(destination.title)"
        }
    }
}
