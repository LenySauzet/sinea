nonisolated struct HubMenuNavigation: Equatable {
    enum Direction {
        case up
        case down
    }

    let selectable: [String]
    private(set) var highlighted: String?

    init(selectable: [String], highlighted: String? = nil) {
        self.selectable = selectable
        self.highlighted = highlighted.flatMap { selectable.contains($0) ? $0 : nil }
    }

    mutating func move(_ direction: Direction) {
        guard !selectable.isEmpty else { return }
        let step = direction == .down ? 1 : -1
        guard let current = highlighted.flatMap(selectable.firstIndex(of:)) else {
            highlighted = direction == .down ? selectable.first : selectable.last
            return
        }
        highlighted = selectable[(current + step + selectable.count) % selectable.count]
    }

    mutating func hover(_ id: String, isHovered: Bool) {
        if isHovered {
            if selectable.contains(id) { highlighted = id }
        } else if highlighted == id {
            highlighted = nil
        }
    }
}
