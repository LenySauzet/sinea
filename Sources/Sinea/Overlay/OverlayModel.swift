import CoreGraphics
import Foundation
import Observation

@Observable
final class OverlayModel {
    private static let noticeDuration = Duration.seconds(4)

    var isOpen = false
    var isPaused = false
    var isPillHovered = false
    var notice: String?
    var pendingRevisions = 0
    var departure: Departure?
    var draftHeight = Metrics.draftMinimumHeight
    var draftMaximumHeight = Metrics.draftMinimumHeight

    var isRevising: Bool { pendingRevisions > 0 }

    func post(_ notice: String) {
        self.notice = notice
        Task { [weak self] in
            try? await Task.sleep(for: Self.noticeDuration)
            guard self?.notice == notice else { return }
            self?.notice = nil
        }
    }
}
