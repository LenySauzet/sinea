import Foundation
import SineaCore
import SineaFlow

final class TypingSession {
    struct CorrectableWord {
        var range: Range<Int>
        var revision: Int
        let leadingLength: Int
        let isFresh: Bool
        let isConfident: Bool
        let casing: Casing
        let alternatives: [String]
        var record: TraceRecord?
        var selection = 0
        var revealsAlternatives = false
    }

    struct RejectedTrace {
        let record: TraceRecord
        let start: Int

        func isRetyped(at offset: Int) -> Bool {
            (start...start + 1).contains(offset)
        }
    }

    static let maximumAlternatives = 5
    static let confidentScoreGap: Float = 1.5
    static let doubleTapInterval: Duration = .milliseconds(400)

    let state: TypingState
    let decoders: DecoderStore
    let personal: PersonalStore
    let settings: SettingsStore
    let predictor = WordPredictor()
    let haptics: Haptics
    let stats: StatsStore
    let traces: Journal
    let phrases: Journal
    let flows: Journal
    let practice: PracticeStore
    let gettingStarted: GettingStarted

    var ink: Ink?
    var pointer: Point?
    var previewedWord: String?
    var lastLiftCompletion: ContinuousClock.Instant?

    var flowReader: FlowReader?
    var landingFlow: Task<Void, Never>?
    var landingFlowCount = 0
    var transcript = LiveTranscript()
    var wordsHeard = 0
    var pendingFlows: [(words: [String], stroke: TimedStroke)] = []

    var fingersOnTrackpad = 0
    var clickedDuringContact = false
    var cascade: Task<Void, Never>?
    var lastTwoFingerClick: ContinuousClock.Instant?
    var glideSteadyAt = ContinuousClock.now

    var recording: PhraseRecording? {
        didSet { state.phrasePrompt = recording?.prompt }
    }

    var correctable: CorrectableWord?
    var rejectedTrace: RejectedTrace?
    var predictions: Task<Void, Never>?
    var observedRevision: Int?
    var lastSpaceTap: ContinuousClock.Instant?
    var lastShiftTap: ContinuousClock.Instant?

    init(
        state: TypingState, decoders: DecoderStore, personal: PersonalStore, settings: SettingsStore, stats: StatsStore, traces: Journal,
        phrases: Journal, flows: Journal, practice: PracticeStore, gettingStarted: GettingStarted
    ) {
        self.state = state
        self.decoders = decoders
        self.personal = personal
        self.settings = settings
        self.stats = stats
        self.traces = traces
        self.phrases = phrases
        self.flows = flows
        self.practice = practice
        self.gettingStarted = gettingStarted
        haptics = Haptics { [settings] in settings.playsHaptics }
    }

    var composer: Composer {
        Composer(language: state.language)
    }

    var snippets: Snippets {
        Snippets(settings.snippets)
    }

    var before: String {
        state.draft.textBeforeSelection
    }

    var currentCorrectable: CorrectableWord? {
        correctable.flatMap { $0.revision == state.draft.revision ? $0 : nil }
    }

    func reset() {
        if ink != nil { cancelInk() }
        point(at: nil)
        predictions?.cancel()
        state.shift = .off
        state.composing = nil
        state.doubtfulWord = nil
        state.completion = nil
        correctable = nil
    }

    func refresh() {
        guard ink == nil else { return }
        if observedRevision != state.draft.revision {
            if observedRevision != nil { stats.noteActivity() }
            observedRevision = state.draft.revision
        }
        detectLanguage()
        if currentCorrectable == nil { correctable = wordAtCaret() }
        let word = currentCorrectable
        state.doubtfulWord = word.flatMap { !$0.isConfident && !$0.isFresh && $0.alternatives.count > 1 ? $0.range : nil }
        state.expectsQuestion = state.draft.isCaretAtEnd && SentenceAdvisor(language: state.language).expectsQuestionMark(after: before)
        if let word, !word.isFresh || word.revealsAlternatives || !word.isConfident {
            showAlternatives(of: word)
        } else {
            requestPredictions()
        }
    }

    func edited() {
        correctable = currentCorrectable
        refresh()
    }

    func handle(_ input: KeyboardInput) {
        if isGliding {
            switch input {
            case .pressed, .clicked: holdGlideSelection()
            case .released, .unclicked: releaseGlideSelection()
            default: break
            }
            return
        }
        switch input {
        case .hovered(let point):
            self.point(at: point)
            if let point, ink != nil { extendInk(to: point) }
        case .pressed(let point):
            self.point(at: point)
            press(at: point)
        case .dragged(let point):
            self.point(at: point)
            ink?.wasDragged = true
            extendInk(to: point)
        case .released(let point):
            self.point(at: point)
            release(at: point)
        case .clicked:
            switch fingersOnTrackpad {
            case 3...:
                clickedDuringContact = true
            case 2:
                clickWithTwoFingers()
            default:
                typeKeyUnderPointer()
            }
        case .unclicked:
            break
        case .secondaryClick:
            if ink != nil { cancelInk() }
            if let backspace = state.layout.keys.first(where: { $0.role == .backspace }) { press(backspace) }
        }
    }

    private func detectLanguage() {
        let language =
            settings.detectsLanguage
            ? LanguageDetector.language(of: state.draft.text, preferring: settings.language)
            : settings.language
        if language != state.language { state.language = language }
    }
}
