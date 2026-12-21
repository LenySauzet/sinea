import Foundation
import Testing

@testable import SineaCore

struct PhraseRecordTests {
    @Test func journalLinesRoundTrip() throws {
        let stroke = TimedStroke(points: [Point(0, 0), Point(1, 0.5)], times: [0, 0.08])
        let record = PhraseRecord(language: .french, layout: .azerty, sentence: "on se retrouve", strokes: [stroke, stroke])
        let line = try String(decoding: JSONEncoder().encode(record), as: UTF8.self)
        #expect(PhraseRecord.all(in: line + "\nnot json\n" + line) == [record, record])
    }

    @Test func traceRecordsWithoutTimesStillDecode() throws {
        let legacy = #"{"id":"6F9619FF-8B86-D011-B42D-00C04FC964FF","language":"fr","layout":"azerty","points":[[0,0],[2,0]],"word":"le"}"#
        #expect(TraceRecord.latest(in: legacy).first?.times == nil)
        #expect(TraceRecord.latest(in: legacy).first?.word == "le")
    }
}
