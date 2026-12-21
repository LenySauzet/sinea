import FoundationModels

public enum AssistAvailability: Equatable, Sendable {
    case available
    case deviceNotEligible
    case turnedOff
    case modelNotReady
    case unknown

    public static var current: AssistAvailability {
        switch SystemLanguageModel.default.availability {
        case .available: .available
        case .unavailable(.deviceNotEligible): .deviceNotEligible
        case .unavailable(.appleIntelligenceNotEnabled): .turnedOff
        case .unavailable(.modelNotReady): .modelNotReady
        case .unavailable: .unknown
        }
    }
}
