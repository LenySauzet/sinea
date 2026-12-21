struct OnboardingActions {
    var startWriting: () -> Void = {}
    var openHub: (HubSection) -> Void = { _ in }
    var readContacts: (Bool) -> Void = { _ in }
    var isKeyboardOpen: () -> Bool = { false }
}
