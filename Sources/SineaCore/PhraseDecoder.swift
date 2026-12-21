import simd

public final class PhraseDecoder: Sendable {
    private struct Path {
        let points: [Point]
        let stroke: [Int]
        let distance: [Float]

        init(strokes: [[Point]], step: Float) {
            var points: [Point] = []
            var stroke: [Int] = []
            for (index, line) in strokes.enumerated() where line.count > 1 {
                let count = max(2, Int((Polyline.length(of: line) / step).rounded()) + 1)
                let samples = Polyline.resample(line, count: count)
                points += samples
                stroke += Array(repeating: index, count: samples.count)
            }
            var distance: [Float] = points.isEmpty ? [] : [0]
            for index in points.indices.dropFirst() {
                let jump = stroke[index] == stroke[index - 1] ? simd_distance(points[index - 1], points[index]) : 0
                distance.append(distance[index - 1] + jump)
            }
            self.points = points
            self.stroke = stroke
            self.distance = distance
        }

        func length(from start: Int, to end: Int) -> Float {
            distance[end] - distance[start]
        }

        func lifts(from start: Int, to end: Int) -> Int {
            stroke[end] - stroke[start]
        }

        func isStrokeEnd(_ index: Int) -> Bool {
            index + 1 < points.count && stroke[index + 1] != stroke[index]
        }
    }

    private struct Partial {
        let score: Float
        let words: [String]
        let context: LanguageModel.Context
    }

    private struct Segment: Hashable {
        let start: Int
        let end: Int
    }

    private static let straightnessSlack: Float = 0.1

    private let decoder: GestureDecoder
    private let languageModel: LanguageModel
    private let weights: PhraseWeights

    public init(decoder: GestureDecoder, languageModel: LanguageModel, weights: PhraseWeights = .standard) {
        self.decoder = decoder
        self.languageModel = languageModel
        self.weights = weights
    }

    public func decode(strokes: [[Point]], segmentation: PhraseSegmentation = .free, limit: Int = 5) -> [PhraseHypothesis] {
        let path = Path(strokes: strokes, step: weights.step)
        guard path.points.count > 1 else { return [] }
        let last = path.points.count - 1
        var beams = [[LanguageModel.Context: Partial]](repeating: [:], count: path.points.count)
        var candidates: [Segment: [Candidate]] = [:]

        func extend(_ partial: Partial, from start: Int, gap: Float) {
            for end in ends(after: start, in: path, segmentation: segmentation) {
                let segment = Segment(start: start, end: end)
                let words = candidates[segment] ?? decoder.decode(Array(path.points[start...end]), limit: weights.candidatesPerSegment)
                candidates[segment] = words
                let coverage = max(path.length(from: start, to: end), 1) / weights.referenceLength
                let crossing = weights.liftCrossing * Float(path.lifts(from: start, to: end))
                for candidate in words {
                    let score =
                        partial.score
                        + weights.trace * candidate.score * coverage
                        + weights.language * languageModel.logProbability(of: candidate.word, after: partial.context)
                        + weights.wordBonus
                        - weights.gapCost * gap
                        - crossing
                    let context = languageModel.extending(partial.context, with: candidate.word)
                    if let existing = beams[end][context], existing.score >= score { continue }
                    beams[end][context] = Partial(score: score, words: partial.words + [candidate.word], context: context)
                }
            }
        }

        extend(Partial(score: 0, words: [], context: .sentenceStart), from: 0, gap: 0)
        for position in 0..<last {
            let survivors = beams[position].values.sorted { $0.score > $1.score }.prefix(weights.beamWidth)
            for partial in survivors {
                for start in starts(after: position, in: path, segmentation: segmentation) {
                    extend(partial, from: start, gap: path.length(from: position, to: start))
                }
            }
        }

        return beams[last].values
            .sorted { $0.score > $1.score }
            .prefix(limit)
            .map { PhraseHypothesis(words: $0.words, score: $0.score) }
    }

    private func starts(after end: Int, in path: Path, segmentation: PhraseSegmentation) -> [Int] {
        if path.isStrokeEnd(end) { return [end + 1] }
        guard segmentation == .free else { return [] }
        var starts = [end]
        var next = end + 1
        while next < path.points.count - 1, path.stroke[next] == path.stroke[end] {
            let travelled = path.length(from: end, to: next)
            guard travelled <= weights.maximumGap else { break }
            let chord = simd_distance(path.points[end], path.points[next])
            guard travelled <= chord * weights.gapStraightness + Self.straightnessSlack else { break }
            starts.append(next)
            next += 1
        }
        return starts
    }

    private func ends(after start: Int, in path: Path, segmentation: PhraseSegmentation) -> [Int] {
        guard segmentation == .free else {
            var end = start
            while end + 1 < path.points.count, path.stroke[end + 1] == path.stroke[start] { end += 1 }
            return [end]
        }
        var ends: [Int] = []
        var end = start + 1
        while end < path.points.count {
            let length = path.length(from: start, to: end)
            guard length <= weights.maximumWordLength else { break }
            if length >= GestureDecoder.minimumTraceLength { ends.append(end) }
            end += 1
        }
        return ends
    }
}
