import Foundation
import SineaCore
import Testing

struct PracticeVerdictTests {
    @Test func aPerfectReadingMatchesEveryWord() {
        let verdict = PracticeVerdict(sentence: "Je t'en prie, Mario", reading: ["je", "t'en", "prie", "mario"], seconds: 4)
        #expect(verdict.isPerfect)
        #expect(verdict.accuracy == 1)
        #expect(verdict.wordsPerMinute == 60)
        #expect(verdict.words.map(\.text) == ["Je", "t'en", "prie,", "Mario"])
        #expect(verdict.words.allSatisfy { $0.mark == .matched })
    }

    @Test func marksMisreadAndMissedWords() {
        let verdict = PracticeVerdict(
            sentence: "tu peux m’envoyer le document avant midi", reading: ["tu", "peux", "m'envoyer", "les", "document", "midi"],
            seconds: 6)
        #expect(verdict.words.map(\.mark) == [.matched, .matched, .matched, .misread(as: "les"), .matched, .missed, .matched])
        #expect(verdict.matched == 5)
        #expect(verdict.expected == 7)
        #expect(verdict.accuracy == 5.0 / 7)
        #expect(verdict.wordsPerMinute == 50)
        #expect(!verdict.isPerfect)
    }

    @Test func extraWordsCostAccuracy() {
        let verdict = PracticeVerdict(sentence: "on se voit", reading: ["on", "se", "se", "voit"], seconds: 2)
        #expect(verdict.matched == 3)
        #expect(verdict.extra == 1)
        #expect(verdict.accuracy == 0.75)
        #expect(!verdict.isPerfect)
    }

    @Test func anEmptyReadingMissesEverything() {
        let verdict = PracticeVerdict(sentence: "il fait beau", reading: [], seconds: 0)
        #expect(verdict.words.allSatisfy { $0.mark == .missed })
        #expect(verdict.accuracy == 0)
        #expect(verdict.wordsPerMinute == 0)
    }

    @Test func aWordWithSeveralTokensShowsWhatWasRead() {
        let verdict = PracticeVerdict(sentence: "est-ce que", reading: ["est", "se", "que"], seconds: 1)
        #expect(verdict.words.map(\.mark) == [.misread(as: "est se"), .matched])
    }

    @Test func becomesAnAttemptKeepingTheMisses() {
        let date = Date(timeIntervalSince1970: 1_000)
        let attempt = PracticeVerdict(sentence: "il fait beau", reading: ["il", "fais"], seconds: 3).attempt(at: date)
        #expect(attempt.sentence == "il fait beau")
        #expect(attempt.date == date)
        #expect(attempt.misses == [PracticeAttempt.Miss(word: 1, reading: "fais"), PracticeAttempt.Miss(word: 2, reading: nil)])
        #expect(attempt.wordsPerMinute == 20)
        #expect(!attempt.isPerfect)
    }
}
