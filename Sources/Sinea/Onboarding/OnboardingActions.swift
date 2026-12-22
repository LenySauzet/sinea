struct OnboardingActions {
    var startWriting: () -> Void = {}
    var openHub: (HubSection) -> Void = { _ in }
    var readContacts: (Bool) -> Void = { _ in }
    var isKeyboardOpen: () -> Bool = { false }
    var openKeyboard: () -> Void = {}
    var closeKeyboard: () -> Void = {}
    var captureSends: (Bool) -> Void = { _ in }
}
