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

    @Test func settingUpLaterLandsOnTheReducedDoneStep() {
        let defaults = MemoryDefaults()
        let model = OnboardingModel(defaults: defaults)
        model.advance()
        model.performQuietAction()
        #expect(model.step == .done)
        #expect(model.isReduced)
        model.advance()
        #expect(model.isFinished)
        #expect(OnboardingModel(defaults: defaults).isFinished)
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

    @Test func peopleWhoSawTheOldWelcomeAreNotAskedAgain() {
        let defaults = MemoryDefaults()
        defaults.set(true, forKey: "hasSeenWelcome")
        #expect(OnboardingModel(defaults: defaults).isFinished)
    }
}
