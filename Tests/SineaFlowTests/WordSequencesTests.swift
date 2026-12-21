import Testing

@testable import SineaFlow

struct WordSequencesTests {
    @Test func sharesIdenticalSequences() {
        var sequences = WordSequences()
        let first = sequences.appending(7, to: sequences.appending(5, to: WordSequences.empty))
        let second = sequences.appending(7, to: sequences.appending(5, to: WordSequences.empty))
        #expect(first == second)
        #expect(sequences.words(in: first) == [5, 7])
        #expect(sequences.words(in: WordSequences.empty).isEmpty)
    }

    @Test func fillsTheContextFromTheTextBeforeThenBoundaries() {
        var sequences = WordSequences()
        let one = sequences.appending(9, to: WordSequences.empty)
        let boundary = CompactLanguageModel.boundary
        #expect(sequences.context(of: one, after: [], length: 3) == [boundary, boundary, 9])
        #expect(sequences.context(of: one, after: [4, 5, 6], length: 3) == [5, 6, 9])
        let four = sequences.appending(13, to: sequences.appending(12, to: sequences.appending(11, to: one)))
        #expect(sequences.context(of: four, after: [4], length: 3) == [11, 12, 13])
    }
}
