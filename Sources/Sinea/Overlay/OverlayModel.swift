import CoreGraphics
import Foundation
import Observation

@Observable
final class OverlayModel {
    var isOpen = false
    var isPillHovered = false
    var notice: String?
    var pendingRevisions = 0
    var departure: Departure?
    var draftHeight = Metrics.draftMinimumHeight
    var draftMaximumHeight = Metrics.draftMinimumHeight

    var isRevising: Bool { pendingRevisions > 0 }
}
