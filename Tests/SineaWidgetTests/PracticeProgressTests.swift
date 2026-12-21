import Foundation
import SineaCore
import Testing

@testable import Sinea

struct PracticeProgressTests {
    private func record(_ sentence: String, seconds: Float) -> PhraseRecord {
        PhraseRecord(
            language: .french, layout: .azerty, sentence: sentence,
            strokes: [TimedStroke(points: [Point(0, 0), Point(1, 0)], times: [0, seconds])])
    }

    @Test func countsEachSentenceOnceAndEstimatesTheRest() {
        let records = (0..<6).map { record("phrase \($0 % 5)", seconds: 12) }
        let progress = PracticeProgress(total: 600, records: records)
        #expect(progress.done == 5)
        #expect(progress.recordings == 6)
        #expect(progress.headline == "5 of 600 sentences traced")
        #expect(progress.secondsPerSentence == 18)
        #expect(progress.timeLeft == "About 2 h 59 min left at your pace.")
    }

    @Test func usesADefaultPaceUntilThereAreEnoughRecordings() {
        let progress = PracticeProgress(total: 600, records: [record("une", seconds: 2)])
        #expect(progress.secondsPerSentence == PracticeProgress.defaultSecondsPerSentence)
        #expect(progress.timeLeft == "About 4 h left.")
        #expect(!progress.isComplete)
        #expect(PracticeProgress(total: 2, records: [record("a", seconds: 1), record("b", seconds: 1)]).isComplete)
    }

    @Test func aSessionSummarisesTheSentencesTracedSinceItStarted() {
        var tracker = PracticeSessionTracker()
        let start = Date(timeIntervalSince1970: 0)
        tracker.start(done: 10, at: start)
        tracker.finish(done: 22, at: start.addingTimeInterval(420))
        #expect(tracker.summary?.text == "12 sentences · 7 min")
        tracker.dismiss()
        #expect(tracker.summary == nil)
        tracker.start(done: 22, at: start)
        tracker.finish(done: 22, at: start)
        #expect(tracker.summary == nil)
    }
}
