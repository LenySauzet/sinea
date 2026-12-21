import Foundation
import SineaSimulation
import Testing

@testable import SineaCore

struct TraceRecordTests {
    @Test func keepsTheLatestVersionOfEachRecord() throws {
        let points = [Point(0, 0), Point(1, 0)]
        let first = TraceRecord(language: .french, layout: .azerty, points: points, word: "plaisir")
        var corrected = first
        corrected.word = "plusieurs"
        let other = TraceRecord(language: .french, layout: .azerty, points: points, word: "salut")
        let journal = try [first, other, corrected].map { String(decoding: try JSONEncoder().encode($0), as: UTF8.self) }.joined(
            separator: "\n")
        #expect(TraceRecord.latest(in: journal).map(\.word) == ["plusieurs", "salut"])
    }

    @Test func evaluatesADecoderOnLabelledTraces() {
        let decoder = Fixtures.frenchDecoder
        let records =
            ["bonjour", "merci", "demain"].map {
                TraceRecord(language: .french, layout: .azerty, points: SyntheticTrace.ideal(for: $0, on: decoder.layout), word: $0)
            } + [TraceRecord(language: .french, layout: .azerty, points: [Point(0, 0), Point(3, 0)], word: nil)]
        let evaluation = DecoderEvaluation(decoder: decoder, records: records)
        #expect(evaluation.samples == 3)
        #expect(evaluation.firstChoice == 1)
    }

    @Test(.enabled(if: ProcessInfo.processInfo.environment["SINEA_TRACES"] != nil))
    func reportsAccuracyOnRecordedTraces() throws {
        let path = try #require(ProcessInfo.processInfo.environment["SINEA_TRACES"])
        let records = TraceRecord.latest(in: try String(contentsOfFile: path, encoding: .utf8))
        for (language, decoder) in [(Language.french, Fixtures.frenchDecoder), (.english, Fixtures.englishDecoder)] {
            let evaluation = DecoderEvaluation(decoder: decoder, records: records.filter { $0.language == language })
            print(
                "\(language.rawValue): \(evaluation.samples) traces · top 1 \(Int(evaluation.firstChoice * 100)) % · top 3 \(Int(evaluation.topThree * 100)) %"
            )
        }
    }
}

private struct DecoderEvaluation {
    let samples: Int
    let firstChoice: Double
    let topThree: Double

    init(decoder: GestureDecoder, records: [TraceRecord]) {
        let labelled = records.filter { $0.word?.isEmpty == false && $0.layout == decoder.layout.id }
        var first = 0
        var three = 0
        for record in labelled {
            let candidates = decoder.decode(record.points, limit: 3).map(\.word)
            if candidates.first == record.word { first += 1 }
            if candidates.contains(where: { $0 == record.word }) { three += 1 }
        }
        samples = labelled.count
        firstChoice = labelled.isEmpty ? 0 : Double(first) / Double(labelled.count)
        topThree = labelled.isEmpty ? 0 : Double(three) / Double(labelled.count)
    }
}
