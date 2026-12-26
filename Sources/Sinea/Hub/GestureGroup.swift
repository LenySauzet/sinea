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
                        title: "Open anywhere", detail: "Swipe down with three fingers, in any app.", demo: .openAnywhere,
                        symbol: "arrow.down",
                        keys: shortcut.map { [$0.keys] } ?? [], isTurnedOff: !opensWithSwipe),
                    HubGesture(
                        title: "Open from the pill", detail: "Point at the pill and click, or swipe up on it with two fingers.",
                        demo: .openFromPill,
                        symbol: "capsule.bottomhalf.filled",
                        isTurnedOff: !showsPill),
                    HubGesture(
                        title: "Close", detail: "Swipe down with two fingers, or click outside. Swiping cancels a trace first.",
                        demo: .close, symbol: "xmark",
                        keys: [["esc"], ["⌘", "W"]]),
                ]),
            GestureGroup(
                title: "Write and send",
                gestures: [
                    HubGesture(
                        title: "Trace a word",
                        detail: "Tap the first letter, tap it again and keep your finger down, slide through the rest, lift.", demo: .trace,
                        symbol: "scribble"),
                    HubGesture(
                        title: "Whole sentence", detail: "Start the same way, then slide from word to word without lifting.",
                        demo: .sentence,
                        symbol: "point.topleft.down.to.point.bottomright.curvepath",
                        note: "French with AZERTY"),
                    HubGesture(
                        title: "Send", detail: "Swipe up with two fingers. Sinea cleans up, then types.", demo: .send, symbol: "arrow.up",
                        keys: [["return"]]),
                    HubGesture(
                        title: "Send as traced", detail: "Inserts your text exactly as you wrote it, without cleanup.",
                        demo: .sendAsTraced, symbol: "option", keys: [["⌥", "return"]]),
                    HubGesture(
                        title: "Type a key", detail: "Press down on a key, with one finger, to type it.", demo: .typeKey,
                        symbol: "hand.point.up.left"),
                ]),
            GestureGroup(
                title: "Edit",
                gestures: [
                    HubGesture(
                        title: "Delete a letter", detail: EditCommand.deleteLetter.instructions + " Deletes the selection if there is one.",
                        demo: .deleteLetter, symbol: "delete.left"),
                    HubGesture(
                        title: "Delete a word", detail: EditCommand.deleteWord.instructions, demo: .deleteWord,
                        symbol: "delete.left.fill"),
                    HubGesture(
                        title: "Undo", detail: EditCommand.undo.instructions, demo: .undo, symbol: "arrow.uturn.backward",
                        keys: [["⌘", "Z"]]),
                    HubGesture(
                        title: "Redo", detail: EditCommand.redo.instructions, demo: .redo, symbol: "arrow.uturn.forward",
                        keys: [["⇧", "⌘", "Z"]]),
                    HubGesture(
                        title: "Move the cursor", detail: "Rest two fingers until the keys fade, then glide. Hold the click to select.",
                        demo: .moveCursor,
                        symbol: "character.cursor.ibeam"),
                    HubGesture(
                        title: "Other readings", detail: "Double-click a word to see what else it could be.", demo: .otherReadings,
                        symbol: "text.magnifyingglass"),
                ]),
        ]
    }
}
