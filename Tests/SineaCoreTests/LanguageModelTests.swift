import Foundation
import Testing

@testable import SineaCore

struct LanguageModelTests {
    private let model = LanguageModel(
        lexicon: Lexicon(language: .french, frequencyList: "le 100\nchat 50\nchien 50"),
        sentences: ["Le chat", "le chat", "le chien"]
    )

    private func context(_ words: String...) -> LanguageModel.Context {
        words.reduce(.sentenceStart) { model.extending($0, with: $1) }
    }

    @Test func tokenizesSentencesKeepingElisions() {
        #expect(LanguageModel.tokens(in: "Qu’il l'a VU, aujourd'hui !") == ["qu'il", "l'a", "vu", "aujourd'hui"])
    }

    @Test func usesTrigramsWhenTheContextWasSeen() {
        #expect(abs(model.logProbability(of: "chat", after: context("le")) - log(Float(2) / 3)) < 1e-5)
    }

    @Test func backsOffToBigramsThenUnigrams() {
        let backoff = log(Float(0.4))
        #expect(abs(model.logProbability(of: "chien", after: context("chat", "le")) - (backoff + log(Float(1) / 3))) < 1e-5)
        #expect(abs(model.logProbability(of: "le", after: context("le", "chat")) - (2 * backoff + log(Float(0.5)))) < 1e-5)
    }

    @Test func givesUnknownWordsTheRarestProbability() {
        let unknown = model.logProbability(of: "licorne", after: context("le", "chat"))
        let rarest = model.logProbability(of: "chien", after: context("le", "chat"))
        #expect(abs(unknown - rarest) < 1e-5)
    }
}
