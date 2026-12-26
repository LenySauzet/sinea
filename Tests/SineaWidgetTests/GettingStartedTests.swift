import Foundation
import Testing

@testable import Sinea

struct GettingStartedTests {
    @Test func startsWithNothingReachedAndShown() {
        let model = GettingStarted(defaults: MemoryDefaults())
        #expect(model.reached.isEmpty)
        #expect(!model.isDismissed && !model.isComplete)
        #expect(model.pending == GettingStarted.Goal.allCases)
        #expect(model.progressTitle == "0 of 7")
    }

    @Test func remembersReachedGoalsAcrossLaunches() {
        let defaults = MemoryDefaults()
        GettingStarted(defaults: defaults).reach(.traceWord)
        GettingStarted(defaults: defaults).reach([.addWord, .traceWord])
        let reopened = GettingStarted(defaults: defaults)
        #expect(reopened.reached == [.traceWord, .addWord])
        #expect(reopened.pending.first == .openWithSwipe)
        #expect(reopened.progressTitle == "2 of 7")
    }

    @Test func reachingAGoalTwiceCountsOnce() {
        let model = GettingStarted(defaults: MemoryDefaults())
        model.reach(.sendText)
        model.reach(.sendText)
        #expect(model.reached.count == 1)
        #expect(model.fraction == 1.0 / 7)
    }

    @Test func completesOnceEveryGoalIsReached() {
        let model = GettingStarted(defaults: MemoryDefaults())
        model.reach(Set(GettingStarted.Goal.allCases.dropLast()))
        #expect(!model.isComplete)
        model.reach(.createSnippet)
        #expect(model.isComplete && model.pending.isEmpty && model.fraction == 1)
    }

    @Test func hidingIsRemembered() {
        let defaults = MemoryDefaults()
        GettingStarted(defaults: defaults).dismiss()
        #expect(GettingStarted(defaults: defaults).isDismissed)
    }

    @Test func existingWritingAndWordsCountAsEvidence() {
        let settings = SettingsStore(defaults: MemoryDefaults())
        let directory = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        let stats = StatsStore(activity: ActivityStore(directory: directory), defaults: MemoryDefaults())
        #expect(GettingStarted.evidence(settings: settings, stats: stats).isEmpty)
        stats.noteTracedWord()
        _ = stats.finishSession(words: 3)
        settings.addCustomWord("Kubernetes")
        settings.addSnippet(trigger: "brb", expansion: "Be right back")
        #expect(GettingStarted.evidence(settings: settings, stats: stats) == [.traceWord, .sendText, .addWord, .createSnippet])
        try? FileManager.default.removeItem(at: directory)
    }

    @Test func gestureGoalsLeadToTheirDemo() {
        #expect(GettingStarted.Goal.fixWithGesture.destination == .gesture(.deleteLetter))
        #expect(GettingStarted.Goal.addWord.destination == .adding(.dictionary))
        #expect(GettingStarted.Goal.createSnippet.destination == .adding(.snippets))
        #expect(GettingStarted.Goal.traceWord.destination == .keyboard)
    }
}
