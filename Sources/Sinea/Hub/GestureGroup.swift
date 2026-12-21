struct GestureGroup: Identifiable {
    let title: String
    let gestures: [HubGesture]

    var id: String { title }

    static func all(shortcut: Shortcut?, opensWithSwipe: Bool, showsPill: Bool) -> [GestureGroup] {
        [
            GestureGroup(
                title: "Open and close",
                gestures: [
                    HubGesture(
                        title: "Open anywhere", detail: "Swipe down with three fingers, in any app.", motion: .swipe(fingers: 3, .down),
                        keys: shortcut.map { [$0.keys] } ?? [], isTurnedOff: !opensWithSwipe),
                    HubGesture(
                        title: "Open from the pill", detail: "Swipe up with two fingers on the pill.", motion: .pill,
                        isTurnedOff: !showsPill),
                    HubGesture(
                        title: "Close", detail: "Swipe down with two fingers. Cancels a trace first.", motion: .swipe(fingers: 2, .down),
                        keys: [["esc"], ["⌘", "W"]]),
                ]),
            GestureGroup(
                title: "Write and send",
                gestures: [
                    HubGesture(title: "Trace a word", detail: "Touch the first letter, slide through the rest, lift.", motion: .trace),
                    HubGesture(
                        title: "Whole sentence", detail: "Keep sliding from word to word without lifting.", motion: .sentence,
                        note: "French with AZERTY"),
                    HubGesture(
                        title: "Send", detail: "Swipe up with two fingers. Sinea cleans up, then types.", motion: .swipe(fingers: 2, .up),
                        keys: [["return"]]),
                    HubGesture(
                        title: "Send as traced", detail: "Inserts your text exactly as you wrote it, without cleanup.",
                        motion: .keys(["⌥", "return"]), keys: [["⌥", "return"]]),
                    HubGesture(
                        title: "Type a key", detail: "Press down on a key, with one finger, to type it.", motion: .click(fingers: 1)),
                ]),
            GestureGroup(
                title: "Edit",
                gestures: [
                    HubGesture(
                        title: "Delete a letter", detail: "Tap with two fingers. Deletes the selection if there is one.",
                        motion: .tap(fingers: 2)),
                    HubGesture(
                        title: "Delete a word", detail: "Swipe left with two fingers, or click with two. Hold to go on.",
                        motion: .swipe(fingers: 2, .left)),
                    HubGesture(
                        title: "Undo", detail: "Swipe right with two fingers.", motion: .swipe(fingers: 2, .right), keys: [["⌘", "Z"]]),
                    HubGesture(title: "Redo", detail: "Tap with three fingers.", motion: .tap(fingers: 3), keys: [["⇧", "⌘", "Z"]]),
                    HubGesture(
                        title: "Move the cursor", detail: "Rest two fingers, then move. Hold the click to select.", motion: .restThenMove),
                    HubGesture(
                        title: "Other readings", detail: "Double-click a word to see what else it could be.", motion: .doubleClickWord),
                ]),
        ]
    }
}
