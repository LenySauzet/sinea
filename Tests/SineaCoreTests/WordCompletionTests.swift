import Testing

@testable import SineaCore

struct WordCompletionTests {
    private let lexicon = Lexicon(
        language: .french,
        frequencyList: """
            mouse 10
            moustache 900
            moustique 100
            mousse 800
            pomme 500
            pommier 80
            mousseline 20
            """)

    @Test func prefersTheMostFrequentCompletion() {
        #expect(lexicon.completion(of: "moust")?.word == "moustache")
        #expect((lexicon.completion(of: "moust")?.share ?? 0) > 0.85)
    }

    @Test func staysUnsureWhenSeveralWordsCompete() {
        #expect((lexicon.completion(of: "mous")?.share ?? 1) < 0.6)
    }

    @Test func weighsTheWordAlreadyTyped() {
        #expect((lexicon.completion(of: "mousse")?.share ?? 1) < 0.1)
        #expect(lexicon.completion(of: "pomm")?.word == "pomme")
        #expect(lexicon.completion(of: "pommier") == nil)
    }
}
