import Foundation
import Observation
import SineaCore

@Observable
final class InboxCenter {
    struct Signals: Equatable {
        var update: AvailableUpdate?
        var milestones: [Milestone] = []
        var learnedWords = 0
        var attention: Capability?
        var license = LicenseState.unconfigured
    }

    static let milestoneWindow = 30
    static let milestoneLimit = 5
    static let trialEndingDays = 3
    static let learnedWordRungs = [25, 100, 250, 500, 1_000, 2_500, 5_000, 10_000]

    private(set) var items: [InboxItem] = []

    @ObservationIgnored private let store: StoredValue<InboxRecord>
    @ObservationIgnored private let signals: () -> Signals
    @ObservationIgnored private let now: () -> Date
    @ObservationIgnored private let calendar: Calendar
    @ObservationIgnored private var latest = Signals()

    init(fileURL: URL, calendar: Calendar = .current, now: @escaping () -> Date = Date.init, signals: @escaping () -> Signals) {
        store = StoredValue(fileURL: fileURL, empty: InboxRecord())
        self.signals = signals
        self.now = now
        self.calendar = calendar
    }

    var unreadCount: Int {
        items.count { !$0.isRead }
    }

    func start() async {
        await store.load()
        track()
    }

    func refresh() {
        apply(signals())
    }

    func markRead(_ id: String) {
        guard items.contains(where: { $0.id == id && !$0.isRead }) else { return }
        store.change { $0.read.insert(id) }
        apply(latest)
    }

    func markAllRead() {
        let unread = items.filter { !$0.isRead }.map(\.id)
        guard !unread.isEmpty else { return }
        store.change { $0.read.formUnion(unread) }
        apply(latest)
    }

    static func kinds(from signals: Signals, today: Day) -> [InboxItem.Kind] {
        var kinds: [InboxItem.Kind] = []
        if let update = signals.update { kinds.append(.update(update)) }
        if let attention = signals.attention { kinds.append(.permission(attention)) }
        switch signals.license {
        case .trial(_, let daysLeft) where daysLeft <= trialEndingDays: kinds.append(.trialEnding(daysLeft: daysLeft))
        case .trialExpired: kinds.append(.trialEnded)
        case .unverified: kinds.append(.licenseUnverified)
        default: break
        }
        if let rung = learnedWordRungs.last(where: { $0 <= signals.learnedWords }) { kinds.append(.learnedWords(rung)) }
        let recent = signals.milestones.filter { $0.day.distance(to: today) <= milestoneWindow }
        kinds += recent.prefix(milestoneLimit).map { .milestone($0) }
        return kinds
    }

    private func track() {
        let current = withObservationTracking(signals) { [weak self] in
            Task { @MainActor in self?.track() }
        }
        apply(current)
    }

    private func apply(_ current: Signals) {
        latest = current
        let date = now()
        let kinds = Self.kinds(from: current, today: Day(date, calendar: calendar))
        let ids = Set(kinds.map(InboxItem.id(of:)))
        let record = store.value
        let unseen = ids.subtracting(record.firstSeen.keys)
        let stale = Set(record.firstSeen.keys).subtracting(ids).filter(Self.isTransient(id:))
        if !unseen.isEmpty || !stale.isEmpty {
            store.change { record in
                for id in unseen { record.firstSeen[id] = date }
                for id in stale {
                    record.firstSeen[id] = nil
                    record.read.remove(id)
                }
            }
        }
        let next = kinds.map { kind in
            let id = InboxItem.id(of: kind)
            return InboxItem(
                kind: kind, date: shownDate(of: kind, seen: store.value.firstSeen[id] ?? date), isRead: store.value.read.contains(id))
        }
        .sorted { $0.date > $1.date }
        if next != items { items = next }
    }

    private func shownDate(of kind: InboxItem.Kind, seen: Date) -> Date {
        guard case .milestone(let milestone) = kind, let end = milestone.day.advanced(by: 1).start(in: calendar) else { return seen }
        return min(seen, end.addingTimeInterval(-60))
    }

    private static func isTransient(id: String) -> Bool {
        ["permission-", "trial-", "license-"].contains { id.hasPrefix($0) }
    }
}
