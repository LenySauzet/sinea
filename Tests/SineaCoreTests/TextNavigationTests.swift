import Testing

@testable import SineaCore

struct TextNavigationTests {
    private let text = "Bonjour l'ami, ça va ?\nTrès bien merci"

    @Test func stepsByCharacterWithinBounds() {
        #expect(TextNavigation.target(from: 0, by: .character, forward: false, in: text) == 0)
        #expect(TextNavigation.target(from: 3, by: .character, forward: true, in: text) == 4)
    }

    @Test func jumpsToWordEdges() {
        #expect(TextNavigation.target(from: 0, by: .word, forward: true, in: text) == 7)
        #expect(TextNavigation.target(from: 7, by: .word, forward: true, in: text) == 9)
        #expect(TextNavigation.target(from: 13, by: .word, forward: false, in: text) == 10)
        #expect(TextNavigation.target(from: 16, by: .word, forward: false, in: text) == 15)
    }

    @Test func reachesParagraphEdges() {
        #expect(TextNavigation.target(from: 27, by: .paragraph, forward: false, in: text) == 23)
        #expect(TextNavigation.target(from: 5, by: .paragraph, forward: true, in: text) == 22)
        #expect(TextNavigation.target(from: 5, by: .document, forward: true, in: text) == text.count)
    }
}
