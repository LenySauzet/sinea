nonisolated enum EditCommand: CaseIterable, Sendable {
    case deleteLetter
    case deleteWord
    case undo
    case redo

    static let bindings: [TrackpadMotion: EditCommand] = [
        .twoFingerTap: .deleteLetter,
        .threeFingerTap: .deleteWord,
        .threeFingerHold: .deleteWord,
        .twoFingerClick: .deleteWord,
        .twoFingerSwipeLeft: .undo,
        .twoFingerSwipeRight: .redo,
    ]

    static func bound(to motion: TrackpadMotion) -> EditCommand? {
        bindings[motion]
    }

    var motions: [TrackpadMotion] {
        TrackpadMotion.allCases.filter { Self.bindings[$0] == self }
    }

    var startingMotions: [TrackpadMotion] {
        motions.filter { !$0.continuesAction }
    }

    var primaryMotion: TrackpadMotion {
        startingMotions.first ?? motions[0]
    }

    var instructions: String {
        let starts = startingMotions.map(\.phrase).joined(separator: ", or ")
        let sentence = starts.prefix(1).uppercased() + starts.dropFirst() + "."
        return motions.contains(where: \.continuesAction) ? sentence + " Hold them down to keep going." : sentence
    }
}
