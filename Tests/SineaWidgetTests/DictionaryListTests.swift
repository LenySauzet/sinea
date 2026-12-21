import Foundation
import Testing

@testable import Sinea

struct DictionaryListTests {
    let counts = ["figma": 41, "swiftui": 64, "bonjour": 12, "merci": 3]

    @Test func yourWordsCountUsesWhateverTheCase() {
        let added = Date(timeIntervalSince1970: 1_800_000_000)
        let entries = DictionaryList.yourWords(["Figma", "Wispr"], dates: ["Figma": added], counts: counts)
        #expect(entries == [DictionaryEntry(word: "Figma", uses: 41, added: added), DictionaryEntry(word: "Wispr", uses: 0)])
    }

    @Test func learnedWordsLeaveOutYourOwn() {
        let learned = DictionaryList.learned(["figma", "bonjour", "merci"], counts: counts, excluding: ["Figma"])
        #expect(Set(learned.map(\.word)) == ["bonjour", "merci"])
    }

    @Test func searchesAndSortsByNameUsesOrDate() {
        let old = Date(timeIntervalSince1970: 0)
        let new = Date(timeIntervalSince1970: 100)
        let entries = [
            DictionaryEntry(word: "trackpad", uses: 87, added: old), DictionaryEntry(word: "Figma", uses: 41, added: new),
            DictionaryEntry(word: "Montréal", uses: 9),
        ]
        #expect(DictionaryList.arranged(entries, matching: "", by: .name).map(\.word) == ["Figma", "Montréal", "trackpad"])
        #expect(DictionaryList.arranged(entries, matching: "", by: .uses).map(\.word) == ["trackpad", "Figma", "Montréal"])
        #expect(DictionaryList.arranged(entries, matching: "", by: .added).map(\.word) == ["Figma", "trackpad", "Montréal"])
        #expect(DictionaryList.arranged(entries, matching: "montreal", by: .name).map(\.word) == ["Montréal"])
    }

    @Test func refusesADuplicateWhateverTheCase() {
        #expect(DictionaryList.problem(adding: " figma ", to: ["Figma"]) == "Already in your dictionary")
        #expect(DictionaryList.problem(adding: "Notion", to: ["Figma"]) == nil)
    }

    @Test func importsOneWordPerLineAndExportsTheSame() {
        #expect(DictionaryList.importedWords(from: "Figma\n\n  Notion \nfigma\r\nXcode") == ["Figma", "Notion", "Xcode"])
        #expect(DictionaryList.exported(["Figma", "Notion"]) == "Figma\nNotion\n")
    }
}
