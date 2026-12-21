import Foundation
import SineaCore
import SineaFlow
import SineaSimulation

let arguments = CommandLine.arguments.dropFirst()
let showsFailures = arguments.contains("--failures")

func argument(after flag: String) -> String? {
    guard let index = arguments.firstIndex(of: flag), arguments.index(after: index) < arguments.endIndex else { return nil }
    return arguments[arguments.index(after: index)]
}

func percent(_ value: Double) -> String {
    String(format: "%5.1f %%", value * 100)
}

if let model = argument(after: "--flow-revise") {
    try await FlowRevision.run(model: model, showsFailures: showsFailures)
    exit(0)
}

if let model = argument(after: "--flow-tune") {
    try await FlowTuning.run(model: model)
    exit(0)
}

if let model = argument(after: "--flow") {
    var weights = FlowSetup.shippedWeights
    if let value: Float = Environment.value("LM") { weights.language = value }
    if let value: Float = Environment.value("BONUS") { weights.wordBonus = value }
    if let value: Int = Environment.value("BEAM") { weights.beamWidth = value }
    if let value: Float = Environment.value("TEMPERATURE") { weights.temperature = value }
    if let value: Float = Environment.value("PRUNE") { weights.pruning = value }
    if let value: Float = Environment.value("LIVEPRUNE") { weights.livePruning = value }
    try await FlowEvaluation.run(model: model, weights: weights, showsFailures: showsFailures)
    exit(0)
}

if let path = argument(after: "--export-lexicon") {
    let destination = URL(filePath: path)
    let lexicon = try BenchData.frenchLexicon()
    try lexicon.entries.map { "\($0.word) \($0.logFrequency)" }.joined(separator: "\n").write(
        to: destination, atomically: true, encoding: .utf8)
    print("\(lexicon.entries.count) mots écrits dans \(destination.path)")
    exit(0)
}

let loading = ContinuousClock.now
let data = try BenchData(tuningCount: 25)
print("Données chargées en \(ContinuousClock.now - loading)")
let coverage = data.coverage(of: data.testPhrases)
print(
    "Phrases de test : \(data.testPhrases.count), mots tracés par toi : \(percent(coverage.recorded)), mots du lexique : \(percent(coverage.known))"
)

var traceWeights = DecoderWeights.standard
traceWeights.frequency = 0
let traceDecoder = GestureDecoder(layout: data.layout, lexicon: data.lexicon, weights: traceWeights)
let wordDecoder = GestureDecoder(layout: data.layout, lexicon: data.lexicon)

func evaluator(_ weights: PhraseWeights) -> Evaluator {
    Evaluator(
        data: data, wordDecoder: wordDecoder,
        phraseDecoder: PhraseDecoder(decoder: traceDecoder, languageModel: data.languageModel, weights: weights))
}

func printFailure(_ phrase: Phrase, _ decoded: [String]) {
    if showsFailures { print("      « \(phrase.words.joined(separator: " ")) » → « \(decoded.joined(separator: " ")) »") }
}

var weights = PhraseWeights.standard
if let value: Float = Environment.value("LM") { weights.language = value }
if let value: Float = Environment.value("BONUS") { weights.wordBonus = value }
if let value: Float = Environment.value("GAP") { weights.gapCost = value }
if let value: Float = Environment.value("STEP") { weights.step = value }

if arguments.contains("--tune") {
    print("\nRéglage sur \(data.tuningPhrases.count) phrases du corpus mises de côté (tracés simulés, geste continu)")
    var best = (accuracy: 0.0, weights: weights)
    for language: Float in [0.6, 1.0, 1.6] {
        for bonus: Float in [-10, -6, -3] {
            for gap: Float in [0.6, 2] {
                var candidate = weights
                candidate.language = language
                candidate.wordBonus = bonus
                candidate.gapCost = gap
                let tally = evaluator(candidate).run(.phrase(.free), style: .continuous, source: .synthetic, phrases: data.tuningPhrases)
                print(
                    "  langue \(language), mot \(bonus), saut \(gap) : mots \(percent(tally.wordAccuracy)), phrases \(percent(tally.phraseAccuracy)), \(Int(tally.millisecondsPerPhrase)) ms"
                )
                if tally.wordAccuracy > best.accuracy { best = (tally.wordAccuracy, candidate) }
            }
        }
    }
    weights = best.weights
    print("  retenu : langue \(weights.language), mot \(weights.wordBonus), saut \(weights.gapCost)")
}

let bench = evaluator(weights)
let phrases = Array(data.testPhrases.prefix(argument(after: "--phrases").flatMap(Int.init) ?? .max))
let runs: [(PhraseStyle, DecodingMethod)] = [
    (.wordByWord, .wordByWord),
    (.wordByWord, .phrase(.atLifts)),
    (.wordByWord, .phrase(.free)),
    (.continuous, .phrase(.free)),
    (.clutched, .phrase(.free)),
]

for source in [BenchData.TraceSource.synthetic, .recorded] {
    print("\nTracés \(source == .synthetic ? "simulés" : "réels quand ils existent")")
    print("  geste            méthode                     mots justes  phrases justes  temps/phrase")
    for (style, method) in runs {
        let tally = bench.run(method, style: style, source: source, phrases: phrases, failures: printFailure)
        let label = style.rawValue.padding(toLength: 16, withPad: " ", startingAt: 0)
        let name = method.description.padding(toLength: 27, withPad: " ", startingAt: 0)
        print(
            "  \(label) \(name) \(percent(tally.wordAccuracy))      \(percent(tally.phraseAccuracy))       \(Int(tally.millisecondsPerPhrase)) ms"
        )
    }
}

if !data.recordedPhrases.isEmpty {
    let strokeCount = data.recordedPhrases.map(\.strokes.count).reduce(0, +)
    print(
        "\nPhrases tracées en un geste par toi : \(data.recordedPhrases.count), \(String(format: "%.1f", Double(strokeCount) / Double(data.recordedPhrases.count))) levers de doigt en moyenne"
    )
    print("  méthode                     mots justes  phrases justes  temps/phrase")
    let methods: [DecodingMethod] = strokeCount > data.recordedPhrases.count ? [.phrase(.free), .phrase(.atLifts)] : [.phrase(.free)]
    for method in methods {
        let tally = bench.run(method, recorded: data.recordedPhrases, failures: printFailure)
        let name = method.description.padding(toLength: 27, withPad: " ", startingAt: 0)
        print("  \(name) \(percent(tally.wordAccuracy))      \(percent(tally.phraseAccuracy))       \(Int(tally.millisecondsPerPhrase)) ms")
    }
}
