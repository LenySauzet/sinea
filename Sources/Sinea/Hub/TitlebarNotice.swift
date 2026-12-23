enum TitlebarNotice: Equatable {
    case problem(message: String, fixTitle: String)
    case update(version: String)
    case license(String)
    case paused

    static func current(problem: AppMenu.Status?, update: String?, license: String?, isPaused: Bool) -> TitlebarNotice? {
        if let problem { return .problem(message: problem.message, fixTitle: problem.fixTitle) }
        if let update { return .update(version: update) }
        if let license { return .license(license) }
        return isPaused ? .paused : nil
    }

    var title: String {
        switch self {
        case .problem(let message, _): message
        case .update(let version): "Update to \(version)"
        case .license(let reminder): reminder
        case .paused: "Paused · Resume"
        }
    }

    var symbol: String {
        switch self {
        case .problem: "exclamationmark.triangle.fill"
        case .update: "arrow.down.circle.fill"
        case .license: Symbol.license
        case .paused: "play.fill"
        }
    }

    var help: String {
        switch self {
        case .problem(_, let fixTitle): fixTitle
        case .update: "Install the update"
        case .license: "Open License Settings"
        case .paused: "Resume Sinea"
        }
    }

    var isProblem: Bool {
        if case .problem = self { true } else { false }
    }
}
