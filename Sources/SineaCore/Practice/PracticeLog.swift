import Foundation

public struct PracticeLog: Codable, Equatable, Sendable {
    public static let capacity = 5_000
    public static let sessionGap: TimeInterval = 30 * 60

    public private(set) var attempts: [PracticeAttempt]

    public init(attempts: [PracticeAttempt] = []) {
        self.attempts = attempts
    }

    public init(from decoder: any Decoder) throws {
        attempts = try decoder.singleValueContainer().decode([PracticeAttempt].self)
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(attempts)
    }

    public var isEmpty: Bool {
        attempts.isEmpty
    }

    public mutating func record(_ attempt: PracticeAttempt) {
        attempts.append(attempt)
        if attempts.count > Self.capacity { attempts.removeFirst(attempts.count - Self.capacity) }
    }

    public var lastSession: PracticeSession? {
        guard var start = attempts.indices.last else { return nil }
        while start > 0, attempts[start].date.timeIntervalSince(attempts[start - 1].date) <= Self.sessionGap {
            start -= 1
        }
        return PracticeSession(attempts: Array(attempts[start...]))
    }

    public var mastered: Int {
        Set(attempts.filter(\.isPerfect).map(\.sentence)).count
    }

    public func recent(_ limit: Int) -> [PracticeAttempt] {
        Array(attempts.suffix(limit).reversed())
    }

    public func streak(endingOn today: Day, calendar: Calendar = .current) -> Int {
        let days = Set(attempts.map { Day($0.date, calendar: calendar) })
        var day = days.contains(today) ? today : today.advanced(by: -1)
        var count = 0
        while days.contains(day) {
            count += 1
            day = day.advanced(by: -1)
        }
        return count
    }
}
