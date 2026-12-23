import Foundation

struct HubActions {
    var openKeyboard: () -> Void = {}
    var togglePractice: () -> Void = {}
    var exportRecordings: () -> Void = {}
    var showWelcome: () -> Void = {}
    var eraseEverything: () -> Void = {}
    var togglePause: () -> Void = {}
    var isPaused: () -> Bool = { false }
    var isPracticing: () -> Bool = { false }
    var loadPractice: () async -> PracticeProgress = { PracticeProgress(total: 0, records: []) }
    var status: () -> AppMenu.Status? = { nil }
    var userName: () -> String = { NSFullUserName() }
    var fix: (Capability) -> Void = { _ in }
    var sendFeedback: (() -> Void)?
    var quit: () -> Void = {}
}
