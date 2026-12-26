import Foundation
import SineaCore
import Testing

@testable import Sinea

final class TypingSessionTests {
    let directory = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString, directoryHint: .isDirectory)
    let state: TypingState
    let session: TypingSession
    let gettingStarted = GettingStarted(defaults: MemoryDefaults())

    init() {
        let settings = SettingsStore(defaults: MemoryDefaults())
        settings.playsHaptics = false
        settings.learnsFromWriting = false
        state = TypingState(layout: .make(settings.layout))
        session = TypingSession(
            state: state,
            decoders: DecoderStore(),
            personal: PersonalStore(directory: directory),
            settings: settings,
            stats: StatsStore(activity: ActivityStore(directory: directory), defaults: MemoryDefaults()),
            traces: Journal(name: "traces", directory: directory),
            phrases: Journal(name: "phrases", directory: directory),
            flows: Journal(name: "flows", directory: directory),
            practice: PracticeStore(directory: directory),
            gettingStarted: gettingStarted
        )
    }

    deinit {
        try? FileManager.default.removeItem(at: directory)
    }

    private func key(_ role: Key.Role) -> Key {
        state.layout.keys.first { $0.role == role }!
    }

    private func type(_ letters: String) {
        for letter in letters { session.press(key(.letter(letter))) }
    }

    @Test func capitalisesTheFirstLetterOfASentence() {
        type("ok")
        #expect(state.draft.text == "Ok")
    }

    @Test func doubleSpaceEndsTheSentence() {
        type("ok")
        session.insertSpace()
        session.insertSpace()
        #expect(state.draft.text == "Ok. ")
    }

    @Test func shiftAppliesOnceUnlessDoubleTapped() {
        state.draft = Draft(text: "a ")
        session.press(key(.shift))
        #expect(state.shift == .once)
        type("bc")
        #expect(state.draft.text == "a Bc")
        session.press(key(.shift))
        session.press(key(.shift))
        #expect(state.shift == .locked)
        type("de")
        #expect(state.draft.text == "a BcDE")
    }

    @Test func deletingAWordTakesItsTrailingSpaces() {
        state.draft = Draft(text: "hello world  ")
        session.deleteWordBackward()
        #expect(state.draft.text == "hello ")
    }

    @Test func swipingLeftUndoesAndRightRedoes() {
        state.draft = Draft(text: "hello world")
        session.deleteWordBackward()
        session.swipeLeft()
        #expect(state.draft.text == "hello world")
        session.swipeRight()
        #expect(state.draft.text == "hello ")
    }

    @Test func aThreeFingerTapDeletesAWord() {
        state.draft = Draft(text: "hello world")
        session.handleTap(fingers: 3)
        #expect(state.draft.text == "hello ")
        #expect(gettingStarted.reached == [.fixWithGesture])
    }

    @Test func aGestureWithNothingToFixReachesNoGoal() {
        session.handleTap(fingers: 3)
        #expect(gettingStarted.reached.isEmpty)
    }

    @Test func cuttingReturnsAndRemovesTheSelection() {
        state.draft = Draft(text: "hello world")
        session.select(0..<6)
        #expect(session.cutSelection() == "hello ")
        #expect(state.draft.text == "world")
        #expect(session.cutSelection() == nil)
    }

    @Test func recordingPhrasesBlocksEditing() {
        state.draft = Draft(text: "hello")
        session.recording = PhraseRecording(sentences: ["un essai"], queue: [0])
        session.perform(.selectAll)
        session.insertSpace()
        #expect(state.draft.text == "hello")
        #expect(state.draft.selection.isEmpty)
    }

    @Test func backspaceWhileRecordingDiscardsTheStrokesAndKeepsTheDraft() {
        state.draft = Draft(text: "hello")
        session.recording = PhraseRecording(sentences: ["un essai"], queue: [0])
        session.recordStroke(TimedStroke(points: [.zero, .one], times: [0, 0.1]))
        #expect(session.recording?.stroke != nil)
        session.perform(.delete(.character, forward: false))
        #expect(session.recording?.stroke == nil)
        #expect(state.draft.text == "hello")
    }

    @Test func recordingPhrasesBlocksTypingCuttingAndRedo() {
        state.draft = Draft(text: "hello world")
        session.deleteWordBackward()
        session.undo()
        session.select(0..<6)
        session.recording = PhraseRecording(sentences: ["un essai"], queue: [0])
        session.insertTyped("x")
        session.redo()
        #expect(session.cutSelection() == nil)
        #expect(state.draft.text == "hello world")
    }

    @Test func phrasesLandInTheOrderTheyWereTraced() async {
        let source = GatedFlowSource()
        session.flowReader = FlowReader(source: source)
        session.finishFlow(TypingSession.Ink(points: [.zero, .one]))
        await source.nextReadStarted()
        session.finishFlow(TypingSession.Ink(points: [.one, .zero]))
        await source.nextReadStarted()
        source.release(1, with: GatedFlowSource.phrase("il", "dort"))
        source.release(0, with: GatedFlowSource.phrase("le", "chat"))
        await session.landingFlow?.value
        #expect(state.draft.text == "Le chat il dort ")
        #expect(session.landingFlow == nil)
        #expect(gettingStarted.reached == [.traceSentence])
    }

    @Test func aPhraseLandingDuringANewStrokeKeepsItsPreview() async {
        let source = GatedFlowSource()
        session.flowReader = FlowReader(source: source)
        session.finishFlow(TypingSession.Ink(points: [.zero, .one]))
        await source.nextReadStarted()
        session.ink = TypingSession.Ink(points: [.zero])
        state.composing = "en"
        source.release(0, with: GatedFlowSource.phrase("le", "chat"))
        await session.landingFlow?.value
        #expect(state.composing == "en")
        #expect(state.draft.text == "Le chat ")
    }
}
