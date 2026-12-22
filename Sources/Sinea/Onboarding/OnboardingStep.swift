enum OnboardingStep: Int, CaseIterable, Identifiable, Comparable {
    case welcome
    case permissions
    case trackpad
    case firstSentence
    case summon
    case done

    var id: Self { self }

    var title: String {
        switch self {
        case .welcome: "Write by *swiping.*"
        case .permissions: "Let Sinea *type for you.*"
        case .trackpad: "Check your *trackpad.*"
        case .firstSentence: "Trace your *first sentence.*"
        case .summon: "Open Sinea from *anywhere.*"
        case .done: "You’re *ready.*"
        }
    }

    var message: String {
        switch self {
        case .welcome: "Trace words on your trackpad, one-handed, in any app.\nSinea cleans them up on this Mac and types them for you."
        case .permissions: "macOS asks once. Sinea types only the text you send,\nand nothing you write leaves this Mac."
        case .trackpad: "Rest three fingers on the trackpad, then swipe down to open Sinea."
        case .firstSentence: "Trace in the real keyboard, below. When the sentence is all there,\nswipe up with two fingers to send it."
        case .summon: "Use the shortcut or the gesture, in any app."
        case .done: Self.readyMessage(shortcut: .optionSpace, opensWithSwipe: true)
        }
    }

    var primaryTitle: String {
        switch self {
        case .welcome: "Get Started"
        case .done: "Start Writing"
        default: "Continue"
        }
    }

    var readsContacts: Bool {
        switch self {
        case .permissions, .trackpad, .firstSentence: true
        case .welcome, .summon, .done: false
        }
    }

    var resumeTitle: String {
        switch self {
        case .permissions: "Typing into apps"
        case .trackpad: "Trackpad check"
        case .firstSentence: "First sentence"
        case .summon: "Shortcut and startup"
        case .welcome, .done: AccentedText.plain(title)
        }
    }

    var resumeDetail: String {
        switch self {
        case .permissions: "Let Sinea paste what you send instead of copying it"
        case .trackpad: "Make sure the three-finger swipe opens Sinea"
        case .firstSentence: "Trace a sentence and see how Sinea cleans it up"
        case .summon: "Choose the shortcut and open Sinea at login"
        case .welcome, .done: message
        }
    }

    var resumeSymbol: String {
        switch self {
        case .permissions: "keyboard.badge.ellipsis"
        case .trackpad: Symbol.trackpad
        case .firstSentence: Symbol.practice
        case .summon: "command"
        case .welcome, .done: Symbol.about
        }
    }

    static let reducedTitle = "You can finish setting up *any time.*"

    static func readyMessage(shortcut: Shortcut?, opensWithSwipe: Bool) -> String {
        switch (shortcut, opensWithSwipe) {
        case (let shortcut?, true): "Press \(shortcut.title) or swipe down with three fingers,\nin any app, whenever you want to write."
        case (let shortcut?, false): "Press \(shortcut.title) in any app,\nwhenever you want to write."
        case (nil, true): "Swipe down with three fingers in any app,\nwhenever you want to write."
        case (nil, false): "Open Sinea from the menu bar, or set a shortcut\nin Settings › General to open it from any app."
        }
    }

    static func < (lhs: OnboardingStep, rhs: OnboardingStep) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}
