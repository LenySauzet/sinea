import Foundation
import Testing

@testable import SineaCore

struct PersonalMemoryTests {
    @Test func keepsTheThreeLatestTracesOfAWord() {
        var model = PersonalModel()
        for offset in 0..<5 {
            model.remember([Point(Float(offset), 0), Point(Float(offset) + 1, 0)], as: "salut")
        }
        let starts = model.rememberedTraces.map { $0.samples[0].x }
        #expect(starts == [2, 3, 4])
        #expect(model.rememberedTraces.allSatisfy { $0.samples.count == PersonalModel.traceSampleCount })
    }

    @Test func ignoresUnusableTraces() {
        var model = PersonalModel()
        model.remember([Point(0, 0)], as: "salut")
        model.remember([Point(0, 0), Point(1, 0)], as: "")
        #expect(Array(model.rememberedTraces).isEmpty)
    }

    @Test func learnsFamiliarityAndAffinityIgnoringCase() {
        var model = PersonalModel()
        model.learn(["Bonne", "Nuit", "bonne", "nuit"])
        #expect(model.familiarity(of: "BONNE") == log1p(2))
        #expect(model.affinity(of: "nuit", after: "bonne") == log1p(2))
        #expect(model.affinity(of: "nuit", after: nil) == 0)
        #expect(model.words(usedAtLeast: 2) == ["bonne", "nuit"])
    }

    @Test func forgetsAWordWithItsPairsAndTraces() {
        var model = PersonalModel()
        model.learn(["bonne", "nuit", "bonne", "nuit"])
        model.remember([Point(0, 0), Point(1, 0)], as: "nuit")
        model.forget("Nuit")
        #expect(model.wordCounts == ["bonne": 2])
        #expect(model.affinity(of: "nuit", after: "bonne") == 0)
        #expect(Array(model.rememberedTraces).isEmpty)
    }
}
