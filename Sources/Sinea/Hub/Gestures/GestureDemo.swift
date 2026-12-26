import SineaCore

nonisolated enum GestureDemo: String, CaseIterable, Hashable, Sendable {
    case openAnywhere
    case openFromPill
    case close
    case trace
    case sentence
    case send
    case sendAsTraced
    case typeKey
    case deleteLetter
    case deleteWord
    case undo
    case redo
    case moveCursor
    case otherReadings

    var beatDuration: Double {
        switch self {
        case .sentence: 5
        case .trace: 3.4
        case .moveCursor: 3
        case .openFromPill: 2.8
        case .close: 2.2
        default: 2.6
        }
    }

    var beatCount: Int {
        self == .close ? 2 : editCommand?.startingMotions.count ?? 1
    }

    var loopDuration: Double {
        beatDuration * Double(beatCount)
    }

    var opensKeyboard: Bool {
        switch self {
        case .openAnywhere, .openFromPill, .close: true
        default: false
        }
    }

    var layoutID: LayoutID {
        self == .sentence ? .azerty : .qwerty
    }

    var tracedWords: [String] {
        switch self {
        case .trace: ["sinea"]
        case .sentence: ["on", "se", "voit"]
        default: []
        }
    }

    var readings: [String] {
        self == .otherReadings ? ["good", "food", "hood"] : []
    }

    var keycaps: [String] {
        self == .sendAsTraced ? ["⌥", "return"] : []
    }

    var editCommand: EditCommand? {
        switch self {
        case .deleteLetter: .deleteLetter
        case .deleteWord: .deleteWord
        case .undo: .undo
        case .redo: .redo
        default: nil
        }
    }
}
