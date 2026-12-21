import Testing

@testable import SineaCore

struct ComposerTypingTests {
    let french = Composer(language: .french)

    @Test func capitalizesATypedLetterThatStartsASentence() {
        #expect(french.characterEdit("m", after: "Oui. ", shift: .off, predecessor: .text).inserting == "M")
        #expect(french.characterEdit("m", after: "Oui\n", shift: .off, predecessor: .text).inserting == "M")
        #expect(french.characterEdit("m", after: "oui ", shift: .off, predecessor: .text).inserting == "m")
        #expect(french.characterEdit("m", after: "oui ", shift: .once, predecessor: .text).inserting == "M")
    }

    @Test func doubleSpaceAfterANumberEndsTheSentence() {
        #expect(french.spaceEdit(after: "Il est 12 ", isSecondTap: true) == TextEdit(deleting: 1, inserting: ". "))
        #expect(french.spaceEdit(after: " ", isSecondTap: true) == TextEdit(inserting: " "))
    }

    @Test func lowercaseKeepsTheWordAsTyped() {
        #expect(french.apply(.lower, to: "iPhone") == "iPhone")
        #expect(Composer(language: .english).apply(.lower, to: "i") == "I")
    }
}
