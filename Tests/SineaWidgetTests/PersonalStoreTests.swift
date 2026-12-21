import Foundation
import Testing

@testable import Sinea

final class PersonalStoreTests {
    let directory = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString, directoryHint: .isDirectory)

    deinit {
        try? FileManager.default.removeItem(at: directory)
    }

    private var fileURL: URL {
        directory.appending(path: "personal.json")
    }

    private func reloaded() async -> PersonalStore {
        let store = PersonalStore(directory: directory)
        await store.load()
        return store
    }

    @Test func learnedWordsSurviveARelaunch() async {
        let store = await reloaded()
        store.learn(from: "bonjour bonjour")
        store.flush()
        #expect(await reloaded().familiarWords == ["bonjour"])
    }

    @Test func wordsLearnedBeforeLoadingAreMergedIntoTheSavedModel() async {
        let first = await reloaded()
        first.learn(from: "salut salut")
        first.flush()
        let second = PersonalStore(directory: directory)
        second.learn(from: "bonjour bonjour")
        await second.load()
        #expect(second.familiarWords == ["salut", "bonjour"])
        second.flush()
        #expect(await reloaded().familiarWords == ["salut", "bonjour"])
    }

    @Test func anUnreadableFileIsMovedAsideRatherThanOverwritten() async throws {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try Data("not json".utf8).write(to: fileURL)
        let store = await reloaded()
        store.learn(from: "bonjour bonjour")
        store.flush()
        #expect(try String(contentsOf: fileURL.appendingPathExtension("bak"), encoding: .utf8) == "not json")
        #expect(await reloaded().familiarWords == ["bonjour"])
    }

    @Test func forgottenWordsLeaveTheFamiliarList() async {
        let store = await reloaded()
        store.learn(from: "bonjour bonjour salut salut salut")
        #expect(store.wordCounts == ["bonjour": 2, "salut": 3])
        store.forget(["Salut"])
        #expect(store.familiarWords == ["bonjour"])
        #expect(store.wordCounts == ["bonjour": 2])
    }
}
