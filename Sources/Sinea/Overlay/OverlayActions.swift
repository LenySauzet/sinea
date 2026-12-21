import SineaCore

struct OverlayActions {
    let toggle: () -> Void
    let pointer: (KeyboardInput) -> Void
    let selectSuggestion: (Int) -> Void
    let select: (Range<Int>) -> Void
    let placeCaret: (Int) -> Void
    let recentTexts: () -> [String]
    let reinsert: (String) -> Void
    let exportRecordings: () -> Void
    let quit: () -> Void
}
