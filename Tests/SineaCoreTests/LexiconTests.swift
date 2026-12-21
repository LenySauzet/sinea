import Testing

@testable import SineaCore

struct LexiconTests {
    @Test func addsElidedFormsOfVowelInitialWords() {
        let lexicon = Lexicon(language: .french, frequencyList: "l' 100\nami 50\nchat 40\nhomme 30").addingElisions()
        #expect(lexicon.contains("l'ami"))
        #expect(lexicon.contains("l'homme"))
        #expect(!lexicon.contains("l'chat"))
    }

    @Test func leavesLanguagesWithoutElisionsUntouched() {
        let lexicon = Lexicon(language: .english, frequencyList: "apple 10\nhouse 5").addingElisions()
        #expect(lexicon.entries.count == 2)
    }
}
