import Foundation
import SineaSimulation
import Testing
import simd

@testable import SineaCore

struct DecodingContextTests {
    @Test func offersOnlyVowelInitialWordsAfterAnElision() {
        let decoder = Fixtures.frenchDecoder
        let trace = SyntheticTrace.ideal(for: "avec", on: decoder.layout)
        let candidates = decoder.decode(trace, context: DecodingContext(followsElision: true))
        #expect(!candidates.isEmpty)
        #expect(candidates.allSatisfy { Lexicon.acceptsElision($0.word) })
    }

    @Test func ignoresDegenerateTraces() {
        #expect(Fixtures.frenchDecoder.decode([]).isEmpty)
        #expect(Fixtures.frenchDecoder.decode([Point(1, 1)]).isEmpty)
    }
}
