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
        case .welcome: "Write by swiping"
        case .permissions: "Let Sinea type for you"
        case .trackpad: "Check your trackpad"
        case .firstSentence: "Trace your first sentence"
        case .summon: "Open Sinea from anywhere"
        case .done: "You’re ready"
        }
    }

    var message: String {
        switch self {
        case .welcome: "Trace words on your trackpad, one-handed, in any app.\nSinea cleans them up on this Mac and types them for you."
        case .permissions: "macOS asks once. Sinea types only the text you send,\nand nothing you write leaves this Mac."
        case .trackpad: "Rest three fingers on the trackpad, then swipe down."
        case .firstSentence: "Touch the first letter, slide through the others, lift.\nWhen it’s all there, swipe up with two fingers."
        case .summon: "Use the shortcut or the gesture, in any app."
        case .done: "Press ⌥ Space or swipe down with three fingers,\nin any app, whenever you want to write."
        }
    }

    var primaryTitle: String {
        switch self {
        case .welcome: "Get Started"
        case .done: "Start Writing"
        default: "Continue"
        }
    }

    var quietTitle: String? {
        switch self {
        case .permissions: "Set Up Later"
        case .trackpad: "Skip"
        case .firstSentence: "Try Again"
        default: nil
        }
    }

    var next: OnboardingStep? {
        OnboardingStep(rawValue: rawValue + 1)
    }

    var previous: OnboardingStep? {
        OnboardingStep(rawValue: rawValue - 1)
    }

    static func < (lhs: OnboardingStep, rhs: OnboardingStep) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}
