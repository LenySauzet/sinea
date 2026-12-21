import SineaCore

enum TextAction: Equatable {
    case move(TextMotion, forward: Bool, extending: Bool)
    case delete(TextMotion, forward: Bool)
    case selectAll
}
