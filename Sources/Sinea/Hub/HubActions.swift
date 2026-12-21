struct HubActions {
    var openKeyboard: () -> Void = {}
    var togglePractice: () -> Void = {}
    var exportRecordings: () -> Void = {}
    var showWelcome: () -> Void = {}
    var isPracticing: () -> Bool = { false }
    var hasRecordings: () -> Bool = { false }
}
