import Foundation
import Testing

@testable import SineaFlow

struct CompactLanguageModelTests {
    @Test func readsScoresAndBacksOff() throws {
        let model = try CompactLanguageModel(data: LanguageFixture.data)
        let le = model.identifier(of: "le")
        let chat = model.identifier(of: "chat")
        #expect(model.score(chat, after: [CompactLanguageModel.boundary, CompactLanguageModel.boundary, le]) == Float(Float16(-0.5)))
        #expect(abs(model.score(le, after: [chat, chat, chat]) - (log(0.4) + model.unigram(le))) < 1e-5)
        #expect(model.identifier(of: "inconnu") == CompactLanguageModel.unknown)
    }

    @Test func rejectsATruncatedFile() {
        let data = LanguageFixture.data
        #expect(throws: CompactLanguageModel.LoadingError.malformed) {
            try CompactLanguageModel(data: data.prefix(data.count - 1))
        }
        #expect(throws: CompactLanguageModel.LoadingError.malformed) {
            try CompactLanguageModel(data: Data("GLM2".utf8) + data.dropFirst(4))
        }
    }

    @Test func scoresAddedWordsLikeRareKnownWords() throws {
        let model = try CompactLanguageModel(data: LanguageFixture.data).adding(["Sinea", "", "le"])
        #expect(model.words.count == LanguageFixture.words.count + 1)
        let sinea = model.identifier(of: "sinea")
        #expect(model.unigram(sinea) == -3)
        #expect(abs(model.score(sinea, after: [model.identifier(of: "le")]) - (log(0.4) - 3)) < 1e-5)
        #expect(
            model.score(model.identifier(of: "chat"), after: [CompactLanguageModel.boundary, sinea])
                == model.score(model.identifier(of: "chat"), after: [CompactLanguageModel.boundary, CompactLanguageModel.unknown]))
    }

    @Test func keepsTheSameModelWhenNothingIsAdded() throws {
        let model = try CompactLanguageModel(data: LanguageFixture.data)
        #expect(model.adding(["Chat", "le"]) === model)
    }
}
