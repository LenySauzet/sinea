import Foundation

struct PracticeSessionTracker: Equatable {
    struct Summary: Equatable {
        let sentences: Int
        let seconds: Double

        var text: String {
            "\(sentences == 1 ? "1 sentence" : "\(HubFormat.count(sentences)) sentences") · \(HubFormat.duration(seconds: seconds))"
        }
    }

    private(set) var startedAt: Date?
    private(set) var doneAtStart = 0
    private(set) var summary: Summary?

    mutating func start(done: Int, at date: Date = .now) {
        startedAt = date
        doneAtStart = done
        summary = nil
    }

    mutating func finish(done: Int, at date: Date = .now) {
        guard let startedAt else { return }
        let sentences = done - doneAtStart
        summary = sentences > 0 ? Summary(sentences: sentences, seconds: date.timeIntervalSince(startedAt)) : nil
        self.startedAt = nil
    }

    mutating func dismiss() {
        summary = nil
    }
}
