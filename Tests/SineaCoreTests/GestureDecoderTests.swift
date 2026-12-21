import Foundation
import SineaSimulation
import Testing
import simd

@testable import SineaCore

struct GestureDecoderTests {
    @Test(arguments: ["bonjour", "merci", "maison", "demain", "travail", "pourquoi", "aujourd'hui"])
    func recognizesAnIdealTrace(of word: String) {
        let decoder = Fixtures.frenchDecoder
        let candidates = decoder.decode(SyntheticTrace.ideal(for: word, on: decoder.layout))
        #expect(candidates.first?.word == word)
    }

    @Test(arguments: ["m'accueillir", "j'ai", "l'homme", "c'est", "qu'il", "d'ailleurs", "n'importe"])
    func recognizesElidedWordsInOneGesture(of word: String) {
        let decoder = Fixtures.frenchDecoder
        let candidates = decoder.decode(SyntheticTrace.ideal(for: word, on: decoder.layout))
        #expect(candidates.first?.word == word)
    }

    @Test func restoresAccentsFromTheLexicon() {
        let decoder = Fixtures.frenchDecoder
        let candidates = decoder.decode(SyntheticTrace.ideal(for: "déjà", on: decoder.layout))
        #expect(candidates.first?.word == "déjà")
    }

    @Test(arguments: [(Language.french, 0.85), (Language.english, 0.88)])
    func handlesSloppyTraces(language: Language, expectedAccuracy: Double) {
        let decoder = language == .french ? Fixtures.frenchDecoder : Fixtures.englishDecoder
        let lexicon = language == .french ? Fixtures.french : Fixtures.english
        let vocabulary = lexicon.entries.prefix(3000).map(\.word).filter { $0.gesturePath.count > 1 }
        var generator = SeededGenerator(seed: 42)

        let trials = 600
        var hits = 0
        for _ in 0..<trials {
            let word = vocabulary[Int(Float(vocabulary.count) * pow(Float.random(in: 0..<1, using: &generator), 2.2))]
            let trace = SyntheticTrace.sloppy(for: word, on: decoder.layout, noise: 0.18, using: &generator)
            if let best = decoder.decode(trace, limit: 1).first, best.word.gesturePath == word.gesturePath {
                hits += 1
            }
        }
        #expect(Double(hits) / Double(trials) >= expectedAccuracy)
    }

    @Test(arguments: [(Language.french, 0.58), (Language.english, 0.68)])
    func handlesHurriedTracesThatCutCorners(language: Language, expectedAccuracy: Double) {
        let decoder = language == .french ? Fixtures.frenchDecoder : Fixtures.englishDecoder
        let lexicon = language == .french ? Fixtures.french : Fixtures.english
        let vocabulary = lexicon.entries.prefix(3000).map(\.word).filter { $0.gesturePath.count > 1 }
        var generator = SeededGenerator(seed: 11)

        let trials = 500
        var hits = 0
        for _ in 0..<trials {
            let word = vocabulary[Int(Float(vocabulary.count) * pow(Float.random(in: 0..<1, using: &generator), 2.2))]
            let trace = SyntheticTrace.hurried(for: word, on: decoder.layout, using: &generator)
            if decoder.decode(trace, limit: 1).first?.word.gesturePath == word.gesturePath { hits += 1 }
        }
        #expect(Double(hits) / Double(trials) >= expectedAccuracy)
    }

    @Test func personalHistoryBreaksTies() {
        let decoder = Fixtures.frenchDecoder
        let trace = SyntheticTrace.ideal(for: "ou", on: decoder.layout)
        #expect(decoder.decode(trace).first?.word == "où")

        var personal = PersonalModel()
        personal.learn(Array(repeating: "ou", count: 40))
        #expect(decoder.decode(trace, context: DecodingContext(personal: personal)).first?.word == "ou")
    }

    @Test func customWordsBecomeSwipeable() {
        let lexicon = Fixtures.french.adding(customWords: ["glisse", "kubernetes"])
        let decoder = GestureDecoder(layout: .make(.azerty), lexicon: lexicon)
        let candidates = decoder.decode(SyntheticTrace.ideal(for: "kubernetes", on: decoder.layout))
        #expect(candidates.first?.word == "kubernetes")
    }
}
