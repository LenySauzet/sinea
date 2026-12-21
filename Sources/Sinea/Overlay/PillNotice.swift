import Foundation

struct PillNotice: Equatable, Identifiable {
    enum Destination: Equatable {
        case settings(SettingsTab)
        case hub(HubSection)
        case finder(URL)
    }

    let id = UUID()
    let text: String
    var destination: Destination?
}
