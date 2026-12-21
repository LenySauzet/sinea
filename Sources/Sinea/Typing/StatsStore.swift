import Foundation
import Observation
import SineaCore

@Observable
final class StatsStore {
    nonisolated static let idleGap: TimeInterval = 8
    private static let key = "stats"

    private(set) var stats: TypingStats
    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let activity: ActivityStore
    @ObservationIgnored private var lastActivity: Date?
    @ObservationIgnored private var activeSeconds: TimeInterval = 0
    @ObservationIgnored private var tally = SessionTally()

    init(activity: ActivityStore, defaults: UserDefaults = .standard) {
        self.activity = activity
        self.defaults = defaults
        stats = defaults.data(forKey: Self.key).flatMap { try? JSONDecoder().decode(TypingStats.self, from: $0) } ?? TypingStats()
    }

    var isEmpty: Bool {
        stats == TypingStats() && activity.log.isEmpty
    }

    func noteActivity(at date: Date = .now) {
        if tally.startedAt == nil { tally.startedAt = date }
        if let lastActivity { activeSeconds += min(date.timeIntervalSince(lastActivity), Self.idleGap) }
        lastActivity = date
    }

    func noteTracedWord() {
        tally.tracedWords += 1
        stats.tracedWords += 1
        save()
        activity.add(ActivityTotals(tracedWords: 1))
    }

    func noteCorrectedWord() {
        stats.correctedWords += 1
        save()
        activity.add(ActivityTotals(correctedWords: 1))
    }

    func noteCorrection() {
        tally.corrections += 1
    }

    func finishSession(words: Int) -> SessionTally {
        stats.words += words
        stats.typingSeconds += activeSeconds
        save()
        activity.add(ActivityTotals(words: words, corrections: tally.corrections, sends: 1, activeSeconds: activeSeconds))
        let finished = tally
        abandonSession()
        return finished
    }

    func abandonSession() {
        lastActivity = nil
        activeSeconds = 0
        tally = SessionTally()
    }

    func reset() {
        stats = TypingStats()
        save()
        activity.erase()
    }

    private func save() {
        defaults.set(try? JSONEncoder().encode(stats), forKey: Self.key)
    }
}
