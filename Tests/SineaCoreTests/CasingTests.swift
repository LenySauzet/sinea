import Testing

@testable import SineaCore

struct CasingTests {
    @Test func detectsTheCasingOfAWord() {
        #expect(Composer.casing(of: "Paris") == .capitalized)
        #expect(Composer.casing(of: "SNCF") == .upper)
        #expect(Composer.casing(of: "l'homme") == .lower)
    }
}
