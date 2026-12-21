import Foundation
import SineaSimulation
import Testing
import simd

@testable import SineaCore

struct GestureMemoryTests {
    private let decoder = Fixtures.frenchDecoder

    private func blend(_ first: String, _ second: String, toward weight: Float) -> [Point] {
        let a = Polyline.resample(SyntheticTrace.ideal(for: first, on: decoder.layout), count: 64)
        let b = Polyline.resample(SyntheticTrace.ideal(for: second, on: decoder.layout), count: 64)
        return zip(a, b).map { simd_mix($0, $1, Point(repeating: weight)) }
    }

    @Test func learnsTheWayAWordIsActuallyDrawn() {
        let habit = blend("plusieurs", "plaisir", toward: 0.7)
        #expect(decoder.decode(habit).first?.word != "plusieurs")

        var personal = PersonalModel()
        personal.remember(habit, as: "plusieurs")
        #expect(decoder.decode(habit, context: DecodingContext(personal: personal)).first?.word == "plusieurs")
    }

    @Test func keepsOtherWordsReachable() {
        var personal = PersonalModel()
        personal.remember(blend("plusieurs", "plaisir", toward: 0.7), as: "plusieurs")
        let plaisir = SyntheticTrace.ideal(for: "plaisir", on: decoder.layout)
        #expect(decoder.decode(plaisir, context: DecodingContext(personal: personal)).first?.word == "plaisir")
    }

    @Test func survivesOlderSavedModels() throws {
        let saved = Data(#"{"wordCounts":{"salut":2},"pairCounts":{}}"#.utf8)
        let model = try JSONDecoder().decode(PersonalModel.self, from: saved)
        #expect(model.familiarity(of: "salut") > 0)
    }
}
