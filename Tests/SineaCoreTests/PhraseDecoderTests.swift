import SineaSimulation
import Testing

@testable import SineaCore

struct PhraseDecoderTests {
    private let words = ["bonjour", "mon", "ami"]

    private var decoder: PhraseDecoder {
        PhraseDecoder(
            decoder: Fixtures.frenchDecoder,
            languageModel: LanguageModel(lexicon: Fixtures.french, sentences: ["bonjour mon ami"])
        )
    }

    @Test(arguments: [PhraseSegmentation.atLifts, .free])
    func readsOneWordPerStroke(segmentation: PhraseSegmentation) {
        let strokes = words.map { SyntheticTrace.ideal(for: $0, on: Fixtures.frenchDecoder.layout) }
        #expect(decoder.decode(strokes: strokes, segmentation: segmentation).first?.words == words)
    }

    @Test func returnsNothingWithoutATrace() {
        #expect(decoder.decode(strokes: []).isEmpty)
        #expect(decoder.decode(strokes: [[Point(1, 1)]]).isEmpty)
    }
}
