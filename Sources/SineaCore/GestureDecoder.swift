import simd

public final class GestureDecoder: Sendable {
    public static let minimumTraceLength: Float = 0.45

    private struct Template: Sendable {
        let word: String
        let samples: [Point]
        let outline: [Point]
        let length: Float
        let logFrequency: Float
    }

    private struct Bucket: Hashable, Sendable {
        let first: Character
        let last: Character
    }

    private struct Gesture {
        let samples: [Point]
        let outline: [Point]
        let length: Float

        init(_ points: [Point]) {
            samples = Polyline.resample(points, count: GestureDecoder.sampleCount)
            outline = Polyline.normalized(samples)
            length = Polyline.length(of: points)
        }
    }

    private static let sampleCount = PersonalModel.traceSampleCount
    private static let lengthSmoothing: Float = 0.6

    public let layout: KeyboardLayout
    private let weights: DecoderWeights
    private let templates: [Template]
    private let buckets: [Bucket: [Int]]
    private let lexicon: Lexicon

    public init(layout: KeyboardLayout, lexicon: Lexicon, weights: DecoderWeights = .standard) {
        var templates: [Template] = []
        var buckets: [Bucket: [Int]] = [:]
        for entry in lexicon.entries {
            let path = entry.word.gesturePath
            let keys = path.compactMap { layout.key(for: $0)?.center }
            guard let first = path.first, let last = path.last, path.count > 1, keys.count == path.count else { continue }
            buckets[Bucket(first: first, last: last), default: []].append(templates.count)
            let gesture = Gesture(keys)
            templates.append(
                Template(
                    word: entry.word,
                    samples: gesture.samples,
                    outline: gesture.outline,
                    length: gesture.length,
                    logFrequency: entry.logFrequency
                ))
        }
        self.layout = layout
        self.weights = weights
        self.templates = templates
        self.buckets = buckets
        self.lexicon = lexicon
    }

    public func decode(_ trace: [Point], context: DecodingContext = DecodingContext(), limit: Int = 6) -> [Candidate] {
        guard let start = trace.first, let end = trace.last, trace.count > 1 else { return [] }
        let gesture = Gesture(trace)
        let starts = layout.letters(near: start, within: weights.endpointRadius)
        let ends = layout.letters(near: end, within: weights.endpointRadius)

        var scored: [Candidate] = []
        for first in starts {
            for last in ends {
                for index in buckets[Bucket(first: first, last: last)] ?? [] {
                    let template = templates[index]
                    guard context.admits(template.word), let score = score(template, against: gesture, context: context) else { continue }
                    scored.append(Candidate(word: template.word, score: score))
                }
            }
        }

        for remembered in context.personal.rememberedTraces {
            let location = Self.meanDistance(gesture.samples, remembered.samples)
            guard location < weights.rememberedReach, context.admits(remembered.word) else { continue }
            let frequency = lexicon.logFrequency(of: remembered.word) ?? lexicon.unfamiliarFrequency
            scored.append(
                Candidate(
                    word: remembered.word,
                    score: -weights.location * location * location + weights.frequency * frequency
                        + personalScore(of: remembered.word, in: context)
                ))
        }

        var seen = Set<String>()
        return Array(scored.sorted { $0.score > $1.score }.filter { seen.insert($0.word).inserted }.prefix(limit))
    }

    private func score(_ template: Template, against gesture: Gesture, context: DecodingContext) -> Float? {
        let location = Self.meanDistance(gesture.samples, template.samples)
        guard location < weights.maximumLocationDistance else { return nil }
        let lengthRatio = log((gesture.length + Self.lengthSmoothing) / (template.length + Self.lengthSmoothing))
        let shape = Self.meanDistance(gesture.outline, template.outline)

        return -weights.location * location * location
            - weights.shape * shape * shape
            - weights.length * lengthRatio * lengthRatio
            + weights.frequency * template.logFrequency
            + personalScore(of: template.word, in: context)
    }

    private func personalScore(of word: String, in context: DecodingContext) -> Float {
        weights.familiarity * context.personal.familiarity(of: word)
            + weights.affinity * context.personal.affinity(of: word, after: context.previousWord)
    }

    private static func meanDistance(_ a: [Point], _ b: [Point]) -> Float {
        var total: Float = 0
        for index in a.indices {
            total += simd_distance(a[index], b[index])
        }
        return total / Float(a.count)
    }
}
