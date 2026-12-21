import Testing

@testable import SineaCore

struct SwipedWordTests {
    @Test func matchesReadingsThatSpanSeveralWords() {
        let swiped = SwipedWord.flowed(
            ["la", "page", "ne", "se", "charge", "pas", "correcte", "ment"],
            alternatives: [
                ["la", "page", "ne", "se", "charge", "pas", "correctement"],
                ["la", "plage", "ne", "se", "charge", "pas", "correcte", "ment"],
            ])
        #expect(swiped.map(\.word) == ["la", "page", "ne", "se", "charge", "pas", "correcte ment"])
        let uncertain = SwipedWord.uncertain(in: "La page ne se charge pas correcte ment", among: swiped)
        #expect(
            uncertain == [
                SwipedWord(word: "page", readings: ["plage"]),
                SwipedWord(word: "correcte ment", readings: ["correctement"]),
            ])
    }

    @Test func findsTheUncertainWordsThatSurvivedEditing() {
        let swiped = [
            SwipedWord(word: "il", readings: []),
            SwipedWord(word: "peut", readings: ["pleut", "petit"]),
            SwipedWord(word: "garde", readings: ["gare"]),
            SwipedWord(word: "depuis", readings: []),
            SwipedWord(word: "c'hommes", readings: ["clés"]),
        ]
        let uncertain = SwipedWord.uncertain(in: "Il peut depuis lundi, mes c’hommes.", among: swiped)
        #expect(
            uncertain == [
                SwipedWord(word: "peut", readings: ["pleut", "petit"]),
                SwipedWord(word: "c'hommes", readings: ["clés"]),
            ])
    }

    @Test func ignoresWordsTypedByHand() {
        let swiped = [SwipedWord(word: "gare", readings: ["garde"])]
        #expect(SwipedWord.uncertain(in: "la gare", among: []).isEmpty)
        #expect(SwipedWord.uncertain(in: "le train", among: swiped).isEmpty)
    }
}
