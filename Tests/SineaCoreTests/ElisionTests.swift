import Testing

@testable import SineaCore

struct ElisionTests {
    @Test(arguments: ["c'est", "qu'on", "l'on", "s'il", "d'abord", "j'ai", "l'homme", "m'accueillir", "d'elle"])
    func keepsGrammaticalElisions(word: String) {
        #expect(Fixtures.french.contains(word))
    }

    @Test(arguments: ["c'hommes", "c'idée", "d'on", "j'il", "m'elle"])
    func dropsElisionsFrenchNeverWrites(word: String) {
        #expect(!Fixtures.french.contains(word))
    }
}
