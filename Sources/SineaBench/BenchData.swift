import Foundation
import SineaCore
import SineaSimulation

struct BenchData {
    enum TraceSource {
        case synthetic
        case recorded
    }

    private static let testPhraseCount = 40
    private static let tuningPhraseLength = 4...8

    let lexicon: Lexicon
    let layout = KeyboardLayout.make(.azerty)
    let testPhrases: [Phrase]
    let tuningPhrases: [Phrase]
    let languageModel: LanguageModel
    let recordedPhrases: [(phrase: Phrase, strokes: [[Point]])]
    private let recordedWords: [String: [[Point]]]

    init(tuningCount: Int) throws {
        lexicon = try Self.frenchLexicon()
        testPhrases = try String(contentsOf: BenchPaths.prompts, encoding: .utf8)
            .split(whereSeparator: \.isNewline)
            .prefix(Self.testPhraseCount)
            .map { Phrase(text: String($0)) }

        let excluded = Set(testPhrases.map { $0.words.joined(separator: " ") })
        var generator = SeededGenerator(seed: 7)
        let sentences = try String(contentsOf: BenchPaths.corpus, encoding: .utf8)
            .split(whereSeparator: \.isNewline)
            .compactMap { $0.split(separator: "\t", maxSplits: 2).last.map(String.init) }
            .filter { !excluded.contains(LanguageModel.tokens(in: $0).joined(separator: " ")) }
            .shuffled(using: &generator)
        let lexicon = lexicon
        tuningPhrases = Array(
            sentences.lazy
                .filter { !$0.contains(where: \.isNumber) }
                .map(Phrase.init(text:))
                .filter { Self.tuningPhraseLength.contains($0.words.count) && $0.words.allSatisfy(lexicon.contains) }
                .prefix(tuningCount))
        let held = Set(tuningPhrases.map(\.text))
        languageModel = LanguageModel(lexicon: lexicon, sentences: sentences.lazy.filter { !held.contains($0) })
        recordedWords = Self.recordedWords()
        let phraseJournal = (try? String(contentsOf: BenchPaths.phraseJournal, encoding: .utf8)) ?? ""
        recordedPhrases = PhraseRecord.all(in: phraseJournal)
            .filter { $0.layout == .azerty && $0.language == .french }
            .map { (Phrase(text: $0.sentence), $0.strokes.map(\.points)) }
    }

    static func frenchLexicon() throws -> Lexicon {
        let frequencyList = try String(contentsOf: BenchPaths.lexicon, encoding: .utf8)
        return Lexicon(language: .french, frequencyList: frequencyList).addingElisions()
    }

    func trace(for word: String, source: TraceSource, using generator: inout SeededGenerator) -> [Point] {
        if source == .recorded, let trace = recordedWords[word]?.randomElement(using: &generator) {
            return trace
        }
        return SyntheticTrace.hurried(for: word, on: layout, using: &generator)
    }

    func coverage(of phrases: [Phrase]) -> (recorded: Double, known: Double) {
        let words = phrases.flatMap(\.words)
        let recorded = words.filter { recordedWords[$0] != nil }.count
        let known = words.filter(lexicon.contains).count
        return (Double(recorded) / Double(words.count), Double(known) / Double(words.count))
    }

    private static func recordedWords() -> [String: [[Point]]] {
        guard let journal = try? String(contentsOf: BenchPaths.wordJournal, encoding: .utf8) else { return [:] }
        var traces: [String: [[Point]]] = [:]
        for record in TraceRecord.latest(in: journal) where record.layout == .azerty {
            guard let word = record.word?.lowercased(), !word.isEmpty else { continue }
            traces[word, default: []].append(record.points)
        }
        return traces
    }
}
