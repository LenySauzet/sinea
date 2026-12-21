import Testing

@testable import SineaCore

struct ComposerTests {
    let french = Composer(language: .french)
    let english = Composer(language: .english)

    @Test func capitalizesTheFirstWord() {
        #expect(french.wordEdit(for: "bonjour", after: "", shift: .off).edit.inserting == "Bonjour")
    }

    @Test func separatesWordsWithASpace() {
        #expect(french.wordEdit(for: "monde", after: "Bonjour", shift: .off).edit.inserting == " monde")
    }

    @Test func joinsAfterElisionAndHyphen() {
        #expect(french.wordEdit(for: "il", after: "Qu'", shift: .off).edit.inserting == "il")
        #expect(french.wordEdit(for: "être", after: "peut-", shift: .off).edit.inserting == "être")
    }

    @Test func capitalizesAfterASentenceEnd() {
        #expect(french.wordEdit(for: "merci", after: "Oui.", shift: .off).edit.inserting == " Merci")
        #expect(french.wordEdit(for: "merci", after: "Oui ?\n", shift: .off).edit.inserting == "Merci")
    }

    @Test func respectsShift() {
        #expect(french.wordEdit(for: "paris", after: "à", shift: .once).edit.inserting == " Paris")
        #expect(french.wordEdit(for: "stop", after: "", shift: .locked).edit.inserting == "STOP")
    }

    @Test func capitalizesEnglishI() {
        #expect(english.wordEdit(for: "i'm", after: "Yes", shift: .off).edit.inserting == " I'm")
    }

    @Test func letterAfterSwipedWordStartsANewWord() {
        let edit = french.characterEdit("a", after: "Il", shift: .off, predecessor: .insertedWord)
        #expect(edit.inserting == " a")
        #expect(french.characterEdit(",", after: "Il", shift: .off, predecessor: .insertedWord).inserting == ",")
        #expect(french.characterEdit("s", after: "Il", shift: .off, predecessor: .text).inserting == "s")
    }

    @Test func appendsASpaceAfterTheWordWhenAsked() {
        #expect(french.wordEdit(for: "bonjour", after: "", shift: .off, appendingSpace: true).edit.inserting == "Bonjour ")
        #expect(french.wordEdit(for: "toi", after: "Bonjour ", shift: .off, appendingSpace: true).edit.inserting == "toi ")
    }

    @Test func punctuationReplacesTheAutomaticSpace() {
        #expect(
            french.characterEdit(".", after: "Merci ", shift: .off, predecessor: .insertedWordAndSpace)
                == TextEdit(deleting: 1, inserting: ". "))
        #expect(
            french.characterEdit("'", after: "aujourd ", shift: .off, predecessor: .insertedWordAndSpace)
                == TextEdit(deleting: 1, inserting: "'"))
        #expect(french.characterEdit("a", after: "Il ", shift: .off, predecessor: .insertedWordAndSpace).inserting == "a")
    }

    @Test func doubleSpaceEndsTheSentence() {
        #expect(french.spaceEdit(after: "Salut ", isSecondTap: true) == TextEdit(deleting: 1, inserting: ". "))
        #expect(french.spaceEdit(after: "Salut. ", isSecondTap: true) == TextEdit(inserting: " "))
        #expect(french.spaceEdit(after: "Salut", isSecondTap: false) == TextEdit(inserting: " "))
    }

    @Test func findsThePreviousWord() {
        #expect(french.previousWord(in: "Je suis très ") == "très")
        #expect(french.previousWord(in: "") == nil)
    }
}
