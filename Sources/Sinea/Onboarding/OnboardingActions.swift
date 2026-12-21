struct OnboardingActions {
    var startWriting: () -> Void = {}
    var openHub: (HubSection) -> Void = { _ in }
}
