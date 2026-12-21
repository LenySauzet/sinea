import Testing

@testable import SineaFlow

struct LiveTranscriptTests {
    private func reading(_ candidates: [[String]], pending: String = "") -> FlowReading {
        FlowReading(candidates: candidates.enumerated().map { FlowCandidate(words: $1, score: -Float($0)) }, pendingLetters: pending)
    }

    @Test func settlesWordsThatStayAgreedOn() {
        var transcript = LiveTranscript()
        let agreed = reading([["je", "passe", "te"], ["je", "passe", "le"], ["je", "passe", "tel"]], pending: "p")
        transcript.update(with: agreed)
        #expect(transcript.settled.isEmpty)
        for _ in 1..<LiveTranscript.settling { transcript.update(with: agreed) }
        #expect(transcript.settled == ["je", "passe"])
        #expect(transcript.tentative == ["te"])
        #expect(transcript.pending == "p")
    }

    @Test func keepsTheShownWordsUntilAChallengerWinsTwice() {
        var transcript = LiveTranscript()
        transcript.update(with: reading([["le", "train"]]))
        transcript.update(with: reading([["le", "trait"]]))
        #expect(transcript.words == ["le", "train"])
        transcript.update(with: reading([["le", "trait"]]))
        #expect(transcript.words == ["le", "trait"])
    }

    @Test func acceptsAChallengerThatKeepsGrowing() {
        var transcript = LiveTranscript()
        transcript.update(with: reading([["le", "train"]]))
        transcript.update(with: reading([["le", "trait", "est"]]))
        transcript.update(with: reading([["le", "trait", "est", "là"]]))
        #expect(transcript.words == ["le", "trait", "est", "là"])
    }

    @Test func extendsWithoutWaiting() {
        var transcript = LiveTranscript()
        transcript.update(with: reading([["on"]]))
        transcript.update(with: reading([["on", "se"]]))
        #expect(transcript.words == ["on", "se"])
    }

    @Test func neverSettlesTheLastWord() {
        var transcript = LiveTranscript()
        for _ in 0..<2 * LiveTranscript.settling { transcript.update(with: reading([["bonjour"]])) }
        #expect(transcript.settled.isEmpty)
        #expect(transcript.tentative == ["bonjour"])
    }
}
