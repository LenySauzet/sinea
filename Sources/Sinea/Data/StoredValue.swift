import Foundation

final class StoredValue<Value: Codable & Sendable> {
    typealias Change = (inout Value) -> Void

    private enum Persistence {
        case loading(pending: [Change])
        case saving
        case readOnly
    }

    let fileURL: URL
    private(set) var value: Value
    private let empty: Value
    private let queue: DispatchQueue
    private var persistence = Persistence.loading(pending: [])

    init(fileURL: URL, empty: Value) {
        self.fileURL = fileURL
        self.empty = empty
        value = empty
        queue = DispatchQueue(label: "app.sinea.stored.\(fileURL.lastPathComponent)", qos: .utility)
    }

    var backupURL: URL {
        fileURL.appendingPathExtension("bak")
    }

    func load(ifMissing makeInitial: @escaping @Sendable () -> Value? = { nil }) async {
        guard case .loading = persistence else { return }
        let read = await withCheckedContinuation { continuation in
            queue.async { [fileURL, empty] in
                continuation.resume(returning: Self.read(fileURL, empty: empty, ifMissing: makeInitial))
            }
        }
        guard case .loading(let pending) = persistence else { return }
        guard var loaded = read.value else {
            persistence = .readOnly
            return
        }
        pending.forEach { $0(&loaded) }
        value = loaded
        persistence = .saving
        if read.isNew || !pending.isEmpty { save() }
    }

    func change(_ apply: @escaping Change) {
        apply(&value)
        switch persistence {
        case .loading(let pending): persistence = .loading(pending: pending + [apply])
        case .saving: save()
        case .readOnly: break
        }
    }

    func erase() {
        value = empty
        persistence = .saving
        queue.async { [fileURL, backupURL] in
            try? FileManager.default.removeItem(at: fileURL)
            try? FileManager.default.removeItem(at: backupURL)
        }
    }

    func flush() {
        queue.sync {}
    }

    private func save() {
        queue.async { [fileURL, value] in
            try? FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
            try? JSONEncoder().encode(value).write(to: fileURL, options: .atomic)
        }
    }

    private nonisolated static func read(_ fileURL: URL, empty: Value, ifMissing makeInitial: () -> Value?) -> (
        value: Value?, isNew: Bool
    ) {
        let files = FileManager.default
        guard files.fileExists(atPath: fileURL.path) else {
            let initial = makeInitial()
            return (initial ?? empty, initial != nil)
        }
        if let data = try? Data(contentsOf: fileURL), let value = try? JSONDecoder().decode(Value.self, from: data) {
            return (value, false)
        }
        let backup = fileURL.appendingPathExtension("bak")
        try? files.removeItem(at: backup)
        return (try? files.moveItem(at: fileURL, to: backup)) == nil ? (nil, false) : (empty, false)
    }
}
