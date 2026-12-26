import Foundation
import Observation
import SineaCore

@Observable
final class PracticeStore {
    private(set) var log = PracticeLog()
    @ObservationIgnored private let stored: StoredValue<PracticeLog>
    @ObservationIgnored private let calendar: Calendar

    init(directory: URL = .sineaSupportDirectory, calendar: Calendar = .current) {
        stored = StoredValue(fileURL: directory.appending(path: "practice.json"), empty: PracticeLog())
        self.calendar = calendar
    }

    var files: [URL] {
        [stored.fileURL, stored.backupURL]
    }

    var streak: Int {
        log.streak(endingOn: Day(.now, calendar: calendar), calendar: calendar)
    }

    func load() async {
        await stored.load()
        log = stored.value
    }

    func record(_ attempt: PracticeAttempt) {
        stored.change { $0.record(attempt) }
        log = stored.value
    }

    func erase() {
        stored.erase()
        log = stored.value
    }

    func flush() {
        stored.flush()
    }
}
