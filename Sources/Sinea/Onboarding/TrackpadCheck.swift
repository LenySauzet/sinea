import Foundation
import Observation
import SineaCore

@Observable
final class TrackpadCheck {
    private(set) var hasReadContact = false
    private(set) var hasSwiped = false
    private(set) var conflict: TrackpadConflict?
    var hasAddressedConflict = false

    @ObservationIgnored private var recognizer = MultitouchSwipeRecognizer()
    @ObservationIgnored private let readConflict: () -> TrackpadConflict?

    init(readConflict: @escaping () -> TrackpadConflict? = TrackpadConflict.system) {
        self.readConflict = readConflict
        conflict = readConflict()
    }

    func checkSystemGestures() {
        let current = readConflict()
        if current != conflict { conflict = current }
    }

    func receive(_ frame: TrackpadFrame) {
        if !hasReadContact { hasReadContact = true }
        if recognizer.track(fingers: frame.fingers, at: frame.time), !hasSwiped { hasSwiped = true }
    }
}
