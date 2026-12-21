struct HubActions {
    var openKeyboard: () -> Void = {}
    var togglePractice: () -> Void = {}
    var exportRecordings: () -> Void = {}
    var showWelcome: () -> Void = {}
    var isPracticing: () -> Bool = { false }
    var loadPractice: () async -> PracticeProgress = { PracticeProgress(total: 0, records: []) }
    var status: (_ openSettings: @escaping () -> Void) -> AppMenu.Status? = { _ in nil }
}
