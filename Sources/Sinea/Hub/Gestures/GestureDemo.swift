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

    var loopDuration: Double {
        self == .sentence ? 4.2 : 2.4
    }

    var opensKeyboard: Bool {
        switch self {
        case .openAnywhere, .openFromPill, .close: true
        default: false
        }
    }

    var showsKeyboard: Bool {
        switch self {
        case .trace, .sentence, .typeKey: true
        default: false
        }
    }

    var keyboardRows: [String] {
        self == .sentence ? ["azertyuiop", "qsdfghjklm", "wxcvbn"] : ["qwertyuiop", "asdfghjkl", "zxcvbnm"]
    }

    var tracedWords: [String] {
        switch self {
        case .trace: ["sinea"]
        case .sentence: ["on", "se", "voit"]
        default: []
        }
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
