import Testing

@testable import SineaCore

struct RevisionCheckTests {
    @Test(arguments: [
        ("On se retrouvé devant la garde", "On se retrouve devant la gare.", [SwipedWord(word: "garde", readings: ["gare"])]),
        ("Il faut changé le mot de passe", "Il faut changer le mot de passe.", []),
        ("Le magasin femme a dix neuf heure", "Le magasin ferme à dix-neuf heures.", [SwipedWord(word: "femme", readings: ["ferme"])]),
        ("euh tu viens ce soir", "Tu viens ce soir ?", []),
        ("Je te rappelle des que possible", "Je te rappelle dès que possible.", []),
    ])
    func acceptsCorrections(original: String, revised: String, readings: [SwipedWord]) {
        #expect(!RevisionCheck.invents(revised, from: original, readings: readings))
    }

    @Test(arguments: [
        ("La otage ne se charge pas correctement", "La prise ne fonctionne pas correctement."),
        ("J'irai trouver une être dans le code", "J'irai trouver une entité dans le code."),
        ("le vient a demande plus de temps", "J'ai demandé plus de temps."),
    ])
    func rejectsInventedWords(original: String, revised: String) {
        #expect(RevisionCheck.invents(revised, from: original))
    }
}
