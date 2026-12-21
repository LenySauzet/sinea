import Foundation
import Observation

@Observable
final class StatsStore {
    private static let key = "stats"
    private static let idleGap: TimeInterval = 8

    private(set) var stats: TypingStats
    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private var lastActivity: Date?
    @ObservationIgnored private var activeSeconds: TimeInterval = 0
    @ObservationIgnored private var tally = SessionTally()

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        stats = defaults.data(forKey: Self.key).flatMap { try? JSONDecoder().decode(TypingStats.self, from: $0) } ?? TypingStats()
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
    }

    func noteCorrectedWord() {
        stats.correctedWords += 1
        save()
    }

    func noteCorrection() {
        tally.corrections += 1
    }

    func finishSession(words: Int) -> SessionTally {
        stats.words += words
        stats.typingSeconds += activeSeconds
        save()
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
    }

    private func save() {
        defaults.set(try? JSONEncoder().encode(stats), forKey: Self.key)
    }
}
