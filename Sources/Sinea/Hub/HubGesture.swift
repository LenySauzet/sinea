struct HubGesture: Identifiable {
    let title: String
    let detail: String
    let motion: GestureMotion
    var keys: [[String]] = []
    var note: String?
    var isTurnedOff = false

    var id: String { title }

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
