struct KeyReference: Identifiable {
    let keys: [[String]]
    let effect: String

    var id: String { effect }

    static let all = [
        KeyReference(keys: [["space"], ["space"]], effect: "Twice: a full stop"),
        KeyReference(keys: [["space"]], effect: "With grey text ahead: accept it"),
        KeyReference(keys: [["tab"], ["⇧", "tab"]], effect: "Next or previous suggestion"),
        KeyReference(keys: [["⇧", "return"]], effect: "New line"),
        KeyReference(keys: [["delete"]], effect: "Right after a traced word: delete it"),
        KeyReference(keys: [["⌘", "A"], ["⌘", "C"]], effect: "Select all, copy the selection or all the text"),
        KeyReference(keys: [["⌘", "X"], ["⌘", "V"]], effect: "Cut, paste"),
        KeyReference(keys: [["⌥", "←"], ["⌘", "→"], ["⌥", "delete"]], effect: "Move and delete by word or line, as anywhere on macOS"),
    ]
}
