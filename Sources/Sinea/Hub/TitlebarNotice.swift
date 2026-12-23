enum TitlebarNotice: Equatable {
    case problem(String)
    case update(version: String)
    case license(String)
    case paused

    static func current(problem: String?, update: String?, license: String?, isPaused: Bool) -> TitlebarNotice? {
        if let problem { return .problem(problem) }
        if let update { return .update(version: update) }
        if let license { return .license(license) }
        return isPaused ? .paused : nil
    }

    var title: String {
        switch self {
        case .problem(let message): message
        case .update(let version): "Update to \(version)"
        case .license(let reminder): reminder
        case .paused: "Paused · Resume"
        }
    }

    var symbol: String {
        switch self {
        case .problem: "exclamationmark.triangle.fill"
        case .update: "arrow.down.circle.fill"
        case .license: "hourglass"
        case .paused: "play.fill"
        }
    }

    var help: String {
        switch self {
        case .problem: "Fix it"
        case .update: "Install the update"
        case .license: "Open License Settings"
        case .paused: "Resume Sinea"
        }
    }
}
