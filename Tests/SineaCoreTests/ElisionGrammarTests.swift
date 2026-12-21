import Testing

@testable import SineaCore

struct ElisionGrammarTests {
    private let lexicon = Lexicon(language: .french, frequencyList: "j' 100\nn' 90\nhésitez 10\nhésite 10\n").addingElisions()

    @Test func keepsElisionsGrammatical() {
        #expect(lexicon.contains("n'hésitez"))
        #expect(lexicon.contains("j'hésite"))
        #expect(!lexicon.contains("j'hésitez"))
    }
}
