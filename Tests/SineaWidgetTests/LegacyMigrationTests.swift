import Foundation
import SineaCore
import Testing

@testable import Sinea

struct LegacyMigrationTests {
    let base = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString, directoryHint: .isDirectory)

    @Test func movesTheLegacyFolderOnce() throws {
        let legacy = base.appending(path: "Glisse/personal.json")
        try FileManager.default.createDirectory(at: legacy.deletingLastPathComponent(), withIntermediateDirectories: true)
        try Data("{}".utf8).write(to: legacy)
        defer { try? FileManager.default.removeItem(at: base) }

        LegacyMigration.moveFolder(in: base)

        #expect(FileManager.default.fileExists(atPath: base.appending(path: "Sinea/personal.json").path))
        #expect(!FileManager.default.fileExists(atPath: base.appending(path: "Glisse").path))
    }

    @Test func leavesAnExistingFolderUntouched() throws {
        try FileManager.default.createDirectory(at: base.appending(path: "Glisse"), withIntermediateDirectories: true)
        try FileManager.default.createDirectory(at: base.appending(path: "Sinea"), withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: base) }

        LegacyMigration.moveFolder(in: base)

        #expect(FileManager.default.fileExists(atPath: base.appending(path: "Glisse").path))
    }
}
