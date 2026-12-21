import Foundation
import SineaCore
import SineaFlow
import simd

extension TypingSession {
    struct Ink {
        var points: [Point]
        var times: [Float] = [0]
        let start = ContinuousClock.now
        var flows = false
        var wasDragged = false
        var touchedSinceStart = false
        var sawSeveralFingers = false
        var startedUnderFinger = false

        var stroke: TimedStroke { TimedStroke(points: points, times: times) }
    }

    private static let tapEchoInterval: Duration = .milliseconds(350)
    private static let trailFadeDuration: Duration = .milliseconds(450)
    private static let minimumPointSpacing: Float = 0.03

    var isTracing: Bool {
        ink != nil
    }

    func point(at point: Point?) {
        pointer = point
        let keyID = point.flatMap(state.layout.key(at:))?.id
        if keyID != state.contactKeyID { state.contactKeyID = keyID }
    }

    func press(at point: Point) {
        guard ink == nil, fingersOnTrackpad < 3 else { return }
        if let key = state.layout.key(at: point), key.letter == nil {
            return press(key)
        }
        let isEchoOfLastLift = lastLiftCompletion.map { .now - $0 < Self.tapEchoInterval } ?? false
        if !isEchoOfLastLift { beginInk(at: point) }
    }

    func typeKeyUnderPointer() {
        if let current = ink {
            guard !current.wasDragged, Polyline.length(of: current.points) < GestureDecoder.minimumTraceLength else { return }
            flowReader?.cancel()
            ink = nil
            state.trail = nil
            clearComposing()
        }
        guard let pointer, let key = state.layout.key(at: pointer), key.letter != nil else { return }
        press(key)
    }

    func release(at point: Point) {
        guard let current = ink, current.wasDragged else { return }
        extendInk(to: point)
        finishInk()
    }

    func extendInk(to point: Point) {
        guard var current = ink else { return }
        if let last = current.points.last, simd_distance(last, point) < Self.minimumPointSpacing { return }
        current.points.append(point)
        current.times.append(Float((ContinuousClock.now - current.start) / .seconds(1)))
        ink = current
        state.trail?.extend(to: point)
        if current.flows {
            flowReader?.track([current.points], after: flowContext)
        } else if recording == nil {
            preview(current.points)
        }
    }

    func cancelInk() {
        flowReader?.cancel()
        ink = nil
        previewedWord = nil
        clearComposing()
        endTrail(accepted: false)
        refresh()
    }

    func finishInk() {
        guard let finished = ink else { return }
        ink = nil
        previewedWord = nil
        let points = finished.points
        let isTrace = Polyline.length(of: points) >= GestureDecoder.minimumTraceLength
        let startsOnBackspace = state.layout.key(at: points[0])?.role == .backspace
        if finished.flows, recording == nil, isTrace, !startsOnBackspace {
            return finishFlow(finished)
        }
        flowReader?.cancel()
        clearComposing()
        if recording != nil {
            endTrail(accepted: true)
            return recordStroke(finished.stroke)
        }
        guard isTrace else {
            endTrail(accepted: true)
            if let key = state.layout.key(at: points[0]) { press(key) }
            return
        }
        if startsOnBackspace {
            endTrail(accepted: true)
            return deleteWordBackward()
        }
        let candidates = decode(points, after: before)
        endTrail(accepted: !candidates.isEmpty)
        insertWord(from: candidates, trace: finished.stroke)
    }

    func insertWord(from candidates: [Candidate], trace: TimedStroke) {
        guard let best = candidates.first else { return refresh() }
        let isConfident = candidates.count < 2 || best.score - candidates[1].score >= Self.confidentScoreGap
        insert(best.word, alternatives: candidates.map(\.word), isConfident: isConfident, trace: trace)
    }

    func decode(_ points: [Point], after context: String) -> [Candidate] {
        guard let decoder = decoders.decoder(for: state.language) ?? decoders.decoder(for: settings.language) else { return [] }
        let elided = context.lowercased().replacingOccurrences(of: "’", with: "'")
        let followsElision = state.language.elisions.contains {
            elided.hasSuffix($0) && !(elided.dropLast($0.count).last?.isLetter ?? false)
        }
        let decodingContext = DecodingContext(
            previousWord: composer.previousWord(in: context), personal: personal.model, followsElision: followsElision)
        return decoder.decode(points, context: decodingContext, limit: Self.maximumAlternatives)
    }

    func clearComposing() {
        state.composing = nil
        state.emphasizedLetters = []
    }

    private func beginInk(at point: Point) {
        predictions?.cancel()
        stats.noteActivity()
        ink = Ink(points: [point], startedUnderFinger: fingersOnTrackpad > 0)
        ink?.flows = prepareFlowReader()
        transcript = LiveTranscript()
        wordsHeard = 0
        state.trail = Trail(startingAt: point)
    }

    func endTrail(accepted: Bool) {
        guard state.trail != nil else { return }
        let ending = Trail.Ending(isAccepted: accepted, date: .now)
        state.trail?.ending = ending
        Task { [weak self] in
            try? await Task.sleep(for: Self.trailFadeDuration)
            guard let self, self.state.trail?.ending == ending else { return }
            self.state.trail = nil
        }
    }

    func preview(_ points: [Point]) {
        guard Polyline.length(of: points) >= GestureDecoder.minimumTraceLength else { return }
        let candidates = decode(points, after: before)
        guard let best = candidates.first else { return clearComposing() }
        if best.word != previewedWord {
            if previewedWord != nil { haptics.play(.step) }
            previewedWord = best.word
        }
        state.composing = composer.wordEdit(for: best.word, after: before, shift: state.shift).edit.inserting
        state.emphasizedLetters = Set(best.word.gesturePath)
        state.completion = nil
        state.suggestionKind = .alternatives
        state.suggestions = candidates.map(\.word)
        state.selectedSuggestion = 0
    }
}
