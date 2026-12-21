import SineaCore

struct OverlayActions {
    let toggle: () -> Void
    let pointer: (KeyboardInput) -> Void
    let selectSuggestion: (Int) -> Void
    let select: (Range<Int>) -> Void
    let placeCaret: (Int) -> Void
    let exportRecordings: () -> Void
    let menu: (_ openSettings: @escaping () -> Void) -> [MenuItem]
    let followNotice: (_ destination: PillNotice.Destination, _ openSettings: @escaping () -> Void) -> Void
}
