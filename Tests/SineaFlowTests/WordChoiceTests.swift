import Testing

@testable import SineaFlow

struct WordChoiceTests {
    @Test func findsTheWordTheReadingsDisagreeOnMost() {
        let reading = FlowReading(
            candidates: [
                FlowCandidate(words: ["je", "l'ai", "réveillé", "hier"], score: -10),
                FlowCandidate(words: ["je", "l'ai", "réveillée", "hier"], score: -10.4),
                FlowCandidate(words: ["je", "l'ai", "réveillé", "fier"], score: -13),
                FlowCandidate(words: ["je", "l'ai"], score: -20),
            ], pendingLetters: "")
        #expect(reading.choices.map(\.alternatives) == [["je"], ["l'ai"], ["réveillé", "réveillée"], ["hier", "fier"]])
        #expect(reading.mostUncertainChoice?.index == 2)
        #expect(abs((reading.mostUncertainChoice?.margin ?? 0) - 0.4) < 0.001)
    }

    @Test func hasNoChoiceWhenAllReadingsAgree() {
        let reading = FlowReading(candidates: [FlowCandidate(words: ["oui"], score: -1)], pendingLetters: "")
        #expect(reading.choices.map(\.isOpen) == [false])
        #expect(reading.mostUncertainChoice == nil)
        #expect(FlowReading.empty.choices.isEmpty)
    }
}
