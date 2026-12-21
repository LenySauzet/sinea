struct HubGesture: Identifiable {
    let title: String
    let detail: String
    let demo: GestureDemo
    let symbol: String
    var keys: [[String]] = []
    var note: String?
    var isTurnedOff = false

    var id: GestureDemo { demo }

    var spokenDescription: String {
        let keys = keys.map { $0.map(KeyCombination.spokenName).joined(separator: " ") }
        var parts = ["\(title).", detail]
        if isTurnedOff {
            parts.append("Turned off in Settings.")
        } else if !keys.isEmpty {
            parts.append("Keys: \(keys.joined(separator: ", or ")).")
        }
        if let note { parts.append("\(note).") }
        return parts.joined(separator: " ")
    }
}
