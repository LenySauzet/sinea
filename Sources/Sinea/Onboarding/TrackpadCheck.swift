import Foundation
import Observation
import SineaCore

@Observable
final class TrackpadCheck {
    private static let tailDuration = 0.18

    private(set) var fingers: [Point] = []
    private(set) var tails: [[Point]] = []
    private(set) var hasReadContact = false
    private(set) var hasSwiped = false
    private(set) var conflict: TrackpadConflict?
    var hasAddressedConflict = false

    @ObservationIgnored var forward: ((TrackpadFrame) -> Void)?
    @ObservationIgnored private var recognizer = MultitouchSwipeRecognizer()
    @ObservationIgnored private var recent: [TrackpadFrame] = []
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
        recent = recent.filter { frame.time - $0.time < Self.tailDuration && $0.fingers.count == frame.fingers.count } + [frame]
        fingers = frame.fingers
        tails = frame.fingers.indices.map { index in recent.map { $0.fingers[index] } }
        forward?(frame)
    }
}
