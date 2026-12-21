import Foundation
import Observation
import SineaCore

@Observable
final class PersonalStore {
    private typealias Change = (inout PersonalModel) -> Void

    private enum Persistence {
        case loading(pending: [Change])
        case saving
        case readOnly
    }

    private static let familiarUse = 2

    @ObservationIgnored private(set) var model = PersonalModel()
    private(set) var familiarWords: Set<String> = []
    @ObservationIgnored private let fileURL: URL
    @ObservationIgnored private let queue = DispatchQueue(label: "app.sinea.personal", qos: .utility)
    @ObservationIgnored private var persistence = Persistence.loading(pending: [])

    init(directory: URL = .sineaSupportDirectory) {
        fileURL = directory.appending(path: "personal.json")
    }

    func load() async {
        guard case .loading = persistence else { return }
        let stored = await withCheckedContinuation { continuation in
            queue.async { [fileURL] in continuation.resume(returning: Self.read(fileURL)) }
        }
        guard case .loading(let pending) = persistence else { return }
        guard var loaded = stored else {
            persistence = .readOnly
            return
        }
        pending.forEach { $0(&loaded) }
        model = loaded
        persistence = .saving
        updateFamiliarWords()
        if !pending.isEmpty { save() }
    }

    func learn(from text: String) {
        let words = Tokenizer.words(in: text)
        change { $0.learn(words) }
    }

    func remember(_ trace: [Point], as word: String) {
        change { $0.remember(trace, as: word) }
    }

    func flush() {
        queue.sync {}
    }

    private func change(_ apply: @escaping Change) {
        apply(&model)
        updateFamiliarWords()
        switch persistence {
        case .loading(let pending): persistence = .loading(pending: pending + [apply])
        case .saving: save()
        case .readOnly: break
        }
    }

    private func updateFamiliarWords() {
        let familiar = model.words(usedAtLeast: Self.familiarUse)
        if familiar != familiarWords { familiarWords = familiar }
    }

    private func save() {
        queue.async { [fileURL, model] in
            try? FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
            try? JSONEncoder().encode(model).write(to: fileURL, options: .atomic)
        }
    }

    private nonisolated static func read(_ fileURL: URL) -> PersonalModel? {
        guard FileManager.default.fileExists(atPath: fileURL.path) else { return PersonalModel() }
        if let data = try? Data(contentsOf: fileURL), let model = try? JSONDecoder().decode(PersonalModel.self, from: data) {
            return model
        }
        let backup = fileURL.appendingPathExtension("bak")
        try? FileManager.default.removeItem(at: backup)
        return (try? FileManager.default.moveItem(at: fileURL, to: backup)) == nil ? nil : PersonalModel()
    }
}
