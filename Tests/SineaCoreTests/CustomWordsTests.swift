import Testing

@testable import SineaCore

struct CustomWordsTests {
    private let lexicon = Lexicon(language: .french, frequencyList: "le 100\nchat 50")

    @Test func addsTrimmedUnknownWordsOnly() {
        let extended = lexicon.adding(customWords: ["  Kubernetes ", "", "chat"])
        #expect(extended.entries.map(\.word) == ["le", "chat", "Kubernetes"])
        #expect(extended.logFrequency(of: "Kubernetes") == lexicon.unfamiliarFrequency)
    }

    @Test func ranksUnfamiliarWordsAsTheRarestOfAShortList() {
        #expect(lexicon.unfamiliarFrequency == lexicon.logFrequency(of: "chat"))
        #expect(Lexicon(language: .english, frequencyList: "").unfamiliarFrequency == 0)
    }
}
