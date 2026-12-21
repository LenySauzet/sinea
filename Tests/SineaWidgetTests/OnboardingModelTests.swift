import Foundation
import Testing

@testable import Sinea

struct OnboardingModelTests {
    @Test func startsAtWelcomeAndResumesAtTheFirstUnfinishedStep() {
        let defaults = MemoryDefaults()
        let model = OnboardingModel(defaults: defaults)
        #expect(model.step == .welcome)
        #expect(!model.isFinished)
        model.advance()
        model.advance()
        #expect(model.step == .trackpad)
        #expect(OnboardingModel(defaults: defaults).step == .trackpad)
    }

    @Test func goingBackKeepsFinishedStepsDone() {
        let model = OnboardingModel(defaults: MemoryDefaults())
        model.advance()
        model.advance()
        model.back()
        #expect(model.step == .permissions)
        #expect(model.isDone(.welcome) && model.isDone(.permissions))
        #expect(!model.isDone(.trackpad))
    }

    @Test func skippingLandsOnTheReducedDoneStep() {
        let defaults = MemoryDefaults()
        let model = OnboardingModel(defaults: defaults)
        model.advance()
        model.advance()
        model.skipRemaining()
        #expect(model.step == .done)
        #expect(model.isReduced)
        #expect(model.skippedSteps == [.trackpad, .firstSentence, .summon])
        model.advance()
        #expect(model.isFinished)
        #expect(OnboardingModel(defaults: defaults).isFinished)
    }

    @Test func settingUpTypingLaterSkipsOnlyThePermission() {
        let model = OnboardingModel(defaults: MemoryDefaults())
        model.advance()
        model.skip()
        #expect(model.step == .trackpad)
        #expect(model.skippedSteps == [.permissions])
        model.back()
        #expect(model.step == .welcome)
    }

    @Test func aResumedStepReturnsToTheDoneStep() {
        let model = OnboardingModel(defaults: MemoryDefaults())
        model.advance()
        model.skipRemaining()
        model.resume(.firstSentence)
        #expect(model.step == .firstSentence)
        model.advance()
        #expect(model.step == .done)
        #expect(model.skippedSteps == [.permissions, .trackpad, .summon])
    }

    @Test func finishingEverySkippedStepRestoresTheFullDoneStep() {
        let model = OnboardingModel(defaults: MemoryDefaults())
        model.advance()
        model.skip()
        #expect(model.isReduced)
        model.resume(.permissions)
        model.advance()
        #expect(!model.isReduced)
        #expect(model.step == .trackpad)
    }

    @Test func showingAgainRestartsButKeepsFinishedSteps() {
        let model = OnboardingModel(defaults: MemoryDefaults())
        for _ in OnboardingStep.allCases { model.advance() }
        #expect(model.isFinished)
        model.restart()
        #expect(model.step == .welcome)
        #expect(!model.isFinished)
        #expect(model.isDone(.permissions))
    }

    @Test func aChangedStepUnblocksContinue() {
        let model = OnboardingModel(defaults: MemoryDefaults())
        model.isContinueBlocked = true
        model.advance()
        #expect(!model.isContinueBlocked)
    }

    @Test func theFirstSentenceIsKept() {
        let defaults = MemoryDefaults()
        let sentence = FirstSentence(
            traced: "sounds good to me", sent: "Sounds good to me.", isCleaned: true, duration: 4.23, words: 4, rightFirstTime: 3,
            date: Date(timeIntervalSince1970: 1_800_000_000))
        OnboardingModel(defaults: defaults).record(sentence)
        #expect(OnboardingModel(defaults: defaults).firstSentence == sentence)
        #expect(sentence.durationText == 4.2.formatted(.number.precision(.fractionLength(1))) + " s")
        #expect(sentence.accuracyText == "3 of 4 words right first time")
        #expect(
            FirstSentence(traced: "a", sent: "A.", isCleaned: true, duration: 0, words: 1, rightFirstTime: 1, date: .now).durationText
                == nil)
    }

    @Test func theLoginItemIsOfferedOnce() {
        let defaults = MemoryDefaults()
        #expect(OnboardingModel(defaults: defaults).offersLoginItem())
        #expect(!OnboardingModel(defaults: defaults).offersLoginItem())
    }

    @Test func theReadyMessageNamesTheShortcutAndOnlyAnEnabledGesture() {
        let controlOptionSpace = Shortcut(legacy: "controlOptionSpace")
        #expect(OnboardingStep.readyMessage(shortcut: controlOptionSpace, opensWithSwipe: true).hasPrefix("Press ⌃⌥ Space or swipe down"))
        #expect(!OnboardingStep.readyMessage(shortcut: .optionSpace, opensWithSwipe: false).contains("swipe"))
    }

    @Test func theReadyMessageWithoutAShortcutOffersTheGestureOrAWayToSetOne() {
        #expect(OnboardingStep.readyMessage(shortcut: nil, opensWithSwipe: true).hasPrefix("Swipe down with three fingers"))
        #expect(OnboardingStep.readyMessage(shortcut: nil, opensWithSwipe: false).contains("set a shortcut"))
    }

    @Test func peopleWhoSawTheOldWelcomeAreNotAskedAgain() {
        let defaults = MemoryDefaults()
        defaults.set(true, forKey: "hasSeenWelcome")
        #expect(OnboardingModel(defaults: defaults).isFinished)
    }
}
