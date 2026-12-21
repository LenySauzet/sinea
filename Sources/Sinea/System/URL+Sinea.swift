import Foundation

nonisolated extension URL {
    static let sineaFolderName = "Sinea"

    static var sineaSupportDirectory: URL {
        applicationSupportDirectory.appending(path: sineaFolderName, directoryHint: .isDirectory)
    }
}
