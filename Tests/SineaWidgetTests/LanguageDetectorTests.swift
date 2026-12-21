import Foundation
import SineaCore
import Testing

@testable import Sinea

struct LanguageDetectorTests {
    @Test func keepsThePreferredLanguageForShortText() {
        #expect(LanguageDetector.language(of: "the cat", preferring: .french) == .french)
    }

    @Test func recognisesASentenceInTheOtherLanguage() {
        #expect(LanguageDetector.language(of: "the weather is lovely today and we are going for a walk", preferring: .french) == .english)
    }
}
