import Foundation

enum LegacyMigration {
    private static let legacyFolderName = "Glisse"
    private static let legacyDefaultsDomain = "app.glisse.keyboard"

    static func run() {
        moveFolder(in: .applicationSupportDirectory)
        moveFolder(in: .cachesDirectory)
        importDefaults(into: .standard)
    }

    static func moveFolder(in base: URL, fileManager: FileManager = .default) {
        let legacy = base.appending(path: legacyFolderName, directoryHint: .isDirectory)
        let current = base.appending(path: URL.sineaFolderName, directoryHint: .isDirectory)
        guard fileManager.fileExists(atPath: legacy.path), !fileManager.fileExists(atPath: current.path) else { return }
        try? fileManager.moveItem(at: legacy, to: current)
    }

    private static func importDefaults(into defaults: UserDefaults) {
        guard let legacy = defaults.persistentDomain(forName: legacyDefaultsDomain), !legacy.isEmpty else { return }
        for (key, value) in legacy where defaults.object(forKey: key) == nil {
            defaults.set(value, forKey: key)
        }
        defaults.removePersistentDomain(forName: legacyDefaultsDomain)
    }
}
