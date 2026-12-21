import AppKit

struct Haptics {
    enum Cue {
        case word
        case step
        case removal
        case structure

        fileprivate var pattern: NSHapticFeedbackManager.FeedbackPattern {
            switch self {
            case .word, .step: .alignment
            case .removal: .generic
            case .structure: .levelChange
            }
        }
    }

    let isEnabled: () -> Bool

    func play(_ cue: Cue) {
        guard isEnabled() else { return }
        NSHapticFeedbackManager.defaultPerformer.perform(cue.pattern, performanceTime: .now)
    }
}
