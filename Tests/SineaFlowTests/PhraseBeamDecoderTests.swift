import Testing

@testable import SineaFlow

struct PhraseBeamDecoderTests {
    private func decoder(adding vocabulary: [String] = []) throws -> PhraseBeamDecoder {
        let model = try CompactLanguageModel(data: LanguageFixture.data).adding(vocabulary)
        return PhraseBeamDecoder(languageModel: model, trie: GestureTrie(languageModel: model))
    }

    @Test func segmentsAContinuousTraceIntoWords() throws {
        #expect(try decoder().decode(LanguageFixture.frames(for: "lechat"), finishing: true).best == ["le", "chat"])
    }

    @Test func sharesAKeyAcrossAWordBoundary() throws {
        #expect(try decoder().decode(LanguageFixture.frames(for: "chatelle"), finishing: true).best == ["chat", "telle"])
    }

    @Test func readsAWordAddedToTheVocabulary() throws {
        #expect(try decoder(adding: ["Lecteur"]).decode(LanguageFixture.frames(for: "lecteur"), finishing: true).best == ["lecteur"])
    }

    @Test func reportsThePendingWordWhileTracing() throws {
        let reading = try decoder().decode(LanguageFixture.frames(for: "lecha"), finishing: false)
        #expect(reading.best == ["le"])
        #expect(reading.pendingLetters == "cha")
    }

    @Test func listsEachWordSequenceOnce() throws {
        let reading = try decoder().decode(LanguageFixture.frames(for: "lechat"), finishing: true, limit: 10)
        #expect(Set(reading.candidates.map(\.words)).count == reading.candidates.count)
        #expect(reading.candidates.map(\.score) == reading.candidates.map(\.score).sorted(by: >))
        #expect(reading.pendingLetters.isEmpty)
    }

    @Test func usesTheTextBeforeAsContext() throws {
        let decoder = try decoder()
        let alone = decoder.decode(LanguageFixture.frames(for: "chat"), finishing: true)
        let afterLe = decoder.decode(LanguageFixture.frames(for: "chat"), before: ["le"], finishing: true)
        #expect(alone.best == ["chat"] && afterLe.best == ["chat"])
        #expect(afterLe.candidates[0].score > alone.candidates[0].score)
    }
}
