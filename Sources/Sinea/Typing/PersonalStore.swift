import Foundation
import Observation
import SineaCore

@Observable
final class PersonalStore {
    private static let familiarUse = 2

    private(set) var familiarWords: Set<String> = []
    private(set) var wordCounts: [String: Int] = [:]
    @ObservationIgnored private let stored: StoredValue<PersonalModel>

    init(directory: URL = .sineaSupportDirectory) {
        stored = StoredValue(fileURL: directory.appending(path: "personal.json"), empty: PersonalModel())
    }

    var model: PersonalModel {
        stored.value
    }

    var files: [URL] {
        [stored.fileURL, stored.backupURL]
    }

    func load() async {
        await stored.load()
        publishWords()
    }

    func learn(from text: String) {
        let words = Tokenizer.words(in: text)
        change { $0.learn(words) }
    }

    func remember(_ trace: [Point], as word: String) {
        change { $0.remember(trace, as: word) }
    }

    func forget(_ words: some Sequence<String>) {
        change { model in
            for word in words { model.forget(word) }
        }
    }

    func restore(_ snapshot: PersonalModel) {
        change { $0 = snapshot }
    }

    func erase() {
        stored.erase()
        publishWords()
    }

    func flush() {
        stored.flush()
    }

    private func change(_ apply: @escaping (inout PersonalModel) -> Void) {
        stored.change(apply)
        publishWords()
    }

    private func publishWords() {
        let familiar = model.words(usedAtLeast: Self.familiarUse)
        if familiar != familiarWords { familiarWords = familiar }
        if model.wordCounts != wordCounts { wordCounts = model.wordCounts }
    }
}
