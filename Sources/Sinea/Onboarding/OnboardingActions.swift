struct OnboardingActions {
    var finish: () -> Void = {}
    var openHub: (HubSection) -> Void = { _ in }
    var readContacts: (Bool) -> Void = { _ in }
    var isKeyboardOpen: () -> Bool = { false }
    var captureSends: (Bool) -> Void = { _ in }
}
