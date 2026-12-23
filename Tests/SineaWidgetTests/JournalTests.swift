import Foundation
import Testing

@testable import Sinea

final class JournalTests {
    private nonisolated struct Entry: Codable, Equatable, Sendable {
        let index: Int
    }

    let directory = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString, directoryHint: .isDirectory)

    deinit {
        try? FileManager.default.removeItem(at: directory)
    }

    private func entries(in journal: Journal) async throws -> [Entry] {
        try await journal.text()
            .split(separator: "\n")
            .map { try JSONDecoder().decode(Entry.self, from: Data($0.utf8)) }
    }

    @Test func appendsOneLinePerRecord() async throws {
        let journal = Journal(name: "test", directory: directory)
        journal.write(Entry(index: 0))
        journal.write(Entry(index: 1))
        #expect(try await entries(in: journal) == [Entry(index: 0), Entry(index: 1)])
        journal.erase()
        journal.flush()
        #expect(!FileManager.default.fileExists(atPath: journal.fileURL.path))
    }

    @Test func dropsTheOldestHalfBeyondCapacity() async throws {
        let journal = Journal(name: "test", capacity: 100, directory: directory)
        for index in 0..<10 { journal.write(Entry(index: index)) }
        let kept = try await entries(in: journal)
        #expect(kept.last == Entry(index: 9))
        #expect(kept.count < 10)
        #expect(kept == kept.sorted { $0.index < $1.index })
    }

    @Test func copyReplacesTheDestinationWithTheJournal() async throws {
        let journal = Journal(name: "test", directory: directory)
        let destination = directory.appending(path: "export.jsonl")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try Data("old".utf8).write(to: destination)
        journal.write(Entry(index: 0))
        await journal.copy(to: destination)
        #expect(try String(contentsOf: destination, encoding: .utf8) == "{\"index\":0}\n")
    }

    @Test func copyKeepsTheDestinationWhenTheJournalIsMissing() async throws {
        let journal = Journal(name: "test", directory: directory)
        let destination = directory.appending(path: "export.jsonl")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try Data("old".utf8).write(to: destination)
        await journal.copy(to: destination)
        #expect(try String(contentsOf: destination, encoding: .utf8) == "old")
    }

    @Test func readsRecordsAndSkipsLinesOfAnotherShape() async {
        let journal = Journal(name: "test", directory: directory)
        journal.write(Entry(index: 0))
        journal.write(["other": "shape"])
        journal.write(Entry(index: 1))
        #expect(await journal.records(of: Entry.self) == [Entry(index: 0), Entry(index: 1)])
    }

    @Test func removesOnlyMatchingRecordsFromDisk() async throws {
        let journal = Journal(name: "test", directory: directory)
        for index in 0..<4 { journal.write(Entry(index: index)) }
        journal.write(["other": "shape"])
        journal.remove(Entry.self) { $0.index.isMultiple(of: 2) }
        journal.flush()
        let lines = try String(contentsOf: journal.fileURL, encoding: .utf8).split(separator: "\n")
        #expect(lines == ["{\"index\":1}", "{\"index\":3}", "{\"other\":\"shape\"}"])
    }

    @Test func removingNothingLeavesTheFileUntouched() async throws {
        let journal = Journal(name: "test", directory: directory)
        journal.write(Entry(index: 0))
        journal.flush()
        let before = try FileManager.default.attributesOfItem(atPath: journal.fileURL.path)[.modificationDate] as? Date
        journal.remove(Entry.self) { _ in false }
        journal.flush()
        let after = try FileManager.default.attributesOfItem(atPath: journal.fileURL.path)[.modificationDate] as? Date
        #expect(before == after)
    }
}
