import Testing

@testable import SineaCore

struct RevisionMergeTests {
    @Test(arguments: [
        ("euh tu viens ce soir ce soir", "Tu viens ce soir ?", "Tu viens ce soir ?"),
        ("je te rappelle des que possible", "Je te rappelle dès que possible.", "Je te rappelle dès que possible."),
        ("il est a la maison ou au bureau", "Il est à la maison, ou au bureau ?", "Il est à la maison, ou au bureau ?"),
    ])
    func keepsPunctuationCasingAndAccents(original: String, revised: String, expected: String) {
        let merged = RevisionMerge.merge(revised, into: original)
        #expect(merged == expected, "\(merged)")
    }

    @Test(arguments: [
        ("je suis désolé de t'avoir blessée", "Je suis désolé de t'avoir blessé.", "Je suis désolé de t'avoir blessée."),
        ("je suis dans la même galère", "Je suis dans la même taille.", "Je suis dans la même galère."),
        ("j'ai un colis pour vous", "J'ai un colis pour vous voir.", "J'ai un colis pour vous."),
        ("je rentre à pied", "Tu t'en tapes.", "Je rentre à pied."),
        ("pense à acheter du pain en rentrant", "Pensez à acheter du pain en entrant.", "Pense à acheter du pain en rentrant."),
        ("tout ce qu'elle veut c'est de l'argent", "Tout ce qu'elle veut, c'est de la argent.", "Tout ce qu'elle veut, c'est de l'argent."),
    ])
    func restoresInventedWords(original: String, revised: String, expected: String) {
        let merged = RevisionMerge.merge(revised, into: original)
        #expect(merged == expected, "\(merged)")
    }

    @Test func doesNotDoublePunctuation() {
        #expect(RevisionMerge.merge("Mon chien n'est pas obéissant, non.", into: "mon chien est obéissant") == "Mon chien est obéissant.")
    }

    @Test func keepsWordsTheRevisionDropped() {
        #expect(
            RevisionMerge.merge("Je préfère la fin du mois.", into: "je préfère attendre la fin du mois")
                == "Je préfère attendre la fin du mois.")
    }
}
