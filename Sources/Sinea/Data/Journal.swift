import Foundation

nonisolated final class Journal: Sendable {
    private static let newline: UInt8 = 0x0A

    let fileURL: URL
    private let capacity: Int?
    private let encoder: JSONEncoder
    private let queue: DispatchQueue

    init(name: String, capacity: Int? = 4_000_000, directory: URL = .sineaSupportDirectory) {
        fileURL = directory.appending(path: "\(name).jsonl")
        self.capacity = capacity
        encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .millisecondsSince1970
        queue = DispatchQueue(label: "app.sinea.journal.\(name)", qos: .utility)
    }

    func write(_ record: some Encodable) {
        guard var line = try? encoder.encode(record) else { return }
        line.append(Self.newline)
        queue.async { [fileURL, capacity, line] in
            Self.append(line, to: fileURL, capacity: capacity)
        }
    }

    func erase() {
        queue.async { [fileURL] in
            try? FileManager.default.removeItem(at: fileURL)
        }
    }

    func text() async -> String {
        await onQueue { [fileURL] in (try? String(contentsOf: fileURL, encoding: .utf8)) ?? "" }
    }

    func records<Record: Decodable & Sendable>(of type: Record.Type) async -> [Record] {
        await onQueue { [fileURL] in
            guard let contents = try? Data(contentsOf: fileURL) else { return [] }
            let decoder = Self.decoder
            return contents.split(separator: Self.newline).compactMap { try? decoder.decode(Record.self, from: $0) }
        }
    }

    func remove<Record: Decodable & Sendable>(_ type: Record.Type, where matches: @escaping @Sendable (Record) -> Bool) {
        queue.async { [fileURL] in
            Self.remove(Record.self, from: fileURL, where: matches)
        }
    }

    func copy(to destination: URL) async {
        await onQueue { [fileURL] in Self.copy(fileURL, to: destination) }
    }

    func flush() {
        queue.sync {}
    }

    private func onQueue<Result: Sendable>(_ work: @escaping @Sendable () -> Result) async -> Result {
        await withCheckedContinuation { continuation in
            queue.async { continuation.resume(returning: work()) }
        }
    }

    private static var decoder: JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .millisecondsSince1970
        return decoder
    }

    private static func remove<Record: Decodable>(_ type: Record.Type, from fileURL: URL, where matches: (Record) -> Bool) {
        guard let contents = try? Data(contentsOf: fileURL) else { return }
        let decoder = decoder
        let lines = contents.split(separator: newline)
        let kept = lines.filter { line in (try? decoder.decode(Record.self, from: line)).map { !matches($0) } ?? true }
        guard kept.count < lines.count else { return }
        var rewritten = Data()
        for line in kept {
            rewritten.append(line)
            rewritten.append(newline)
        }
        try? rewritten.write(to: fileURL, options: .atomic)
    }

    private static func copy(_ source: URL, to destination: URL) {
        let files = FileManager.default
        guard
            files.fileExists(atPath: source.path),
            let staging = try? files.url(for: .itemReplacementDirectory, in: .userDomainMask, appropriateFor: destination, create: true)
        else { return }
        defer { try? files.removeItem(at: staging) }
        let staged = staging.appending(path: destination.lastPathComponent)
        guard (try? files.copyItem(at: source, to: staged)) != nil else { return }
        if files.fileExists(atPath: destination.path) {
            _ = try? files.replaceItemAt(destination, withItemAt: staged)
        } else {
            try? files.moveItem(at: staged, to: destination)
        }
    }

    private static func append(_ line: Data, to fileURL: URL, capacity: Int?) {
        guard let handle = try? FileHandle(forWritingTo: fileURL) else {
            try? FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
            try? line.write(to: fileURL, options: .atomic)
            return
        }
        let size = (try? handle.seekToEnd()) ?? 0
        try? handle.write(contentsOf: line)
        try? handle.close()
        if let capacity, size > capacity { dropOlderHalf(of: fileURL) }
    }

    private static func dropOlderHalf(of fileURL: URL) {
        guard
            let contents = try? Data(contentsOf: fileURL, options: .alwaysMapped),
            let cut = contents[(contents.startIndex + contents.count / 2)...].firstIndex(of: newline)
        else { return }
        try? contents[(cut + 1)...].write(to: fileURL, options: .atomic)
    }
}
