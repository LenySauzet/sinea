import CoreGraphics
import Foundation
import Observation

@Observable
final class OverlayModel {
    private static let noticeDuration = Duration.seconds(4)
    static let repeatedNoticeQuietTime: TimeInterval = 600

    var isOpen = false
    var isPaused = false
    var isPillHovered = false
    var dockLift: CGFloat = 0
    var notice: PillNotice?
    var pendingRevisions = 0
    var departure: Departure?
    var draftHeight = Metrics.draftMinimumHeight
    var draftMaximumHeight = Metrics.draftMinimumHeight
    @ObservationIgnored private var noticesShown: [String: Date] = [:]

    var isRevising: Bool { pendingRevisions > 0 }

    @discardableResult
    func post(_ text: String, opening destination: PillNotice.Destination? = nil, at now: Date = .now) -> Bool {
        if let shown = noticesShown[text], now.timeIntervalSince(shown) < Self.repeatedNoticeQuietTime { return false }
        noticesShown[text] = now
        let notice = PillNotice(text: text, destination: destination)
        self.notice = notice
        Task { [weak self] in
            try? await Task.sleep(for: Self.noticeDuration)
            guard self?.notice == notice else { return }
            self?.notice = nil
        }
        return true
    }
}
