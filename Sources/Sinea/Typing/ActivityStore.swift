import Foundation
import Observation
import SineaCore

@Observable
final class ActivityStore {
    private(set) var log = ActivityLog()
    @ObservationIgnored private let stored: StoredValue<ActivityLog>
    @ObservationIgnored private let sendsURL: URL
    @ObservationIgnored private let calendar: Calendar

    init(directory: URL = .sineaSupportDirectory, sendsURL: URL? = nil, calendar: Calendar = .current) {
        stored = StoredValue(fileURL: directory.appending(path: "activity.json"), empty: ActivityLog())
        self.sendsURL = sendsURL ?? directory.appending(path: "sends.jsonl")
        self.calendar = calendar
    }

    var files: [URL] {
        [stored.fileURL, stored.backupURL]
    }

    var today: ActivityTotals {
        log[day(of: .now)]
    }

    func day(of date: Date) -> Day {
        Day(date, calendar: calendar)
    }

    func load() async {
        await stored.load { [sendsURL, calendar] in Self.backfill(from: sendsURL, calendar: calendar) }
        log = stored.value
    }

    func add(_ totals: ActivityTotals, at date: Date = .now) {
        let day = day(of: date)
        stored.change { $0.add(totals, on: day) }
        log = stored.value
    }

    func erase() {
        stored.erase()
        log = stored.value
    }

    func flush() {
        stored.flush()
    }

    nonisolated static func backfill(from sendsURL: URL, calendar: Calendar) -> ActivityLog? {
        guard let text = try? String(contentsOf: sendsURL, encoding: .utf8) else { return nil }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .millisecondsSince1970
        var log = ActivityLog()
        for line in text.split(whereSeparator: \.isNewline) {
            guard let sent = try? decoder.decode(SentText.self, from: Data(line.utf8)) else { continue }
            let words = Tokenizer.words(in: sent.original).count
            let elapsed = sent.confirmedAt.timeIntervalSince(sent.startedAt ?? sent.confirmedAt)
            let estimatedSeconds = min(max(elapsed, 0), Double(words) * StatsStore.idleGap)
            log.add(
                ActivityTotals(words: words, corrections: sent.corrections, sends: 1, activeSeconds: estimatedSeconds),
                on: Day(sent.confirmedAt, calendar: calendar))
        }
        return log.isEmpty ? nil : log
    }
}
