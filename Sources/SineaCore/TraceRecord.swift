import Foundation

public struct TraceRecord: Sendable, Codable, Equatable, Identifiable {
    public let id: UUID
    public let language: Language
    public let layout: LayoutID
    public let points: [Point]
    public let times: [Float]?
    public var word: String?

    public init(id: UUID = UUID(), language: Language, layout: LayoutID, points: [Point], times: [Float]? = nil, word: String?) {
        self.id = id
        self.language = language
        self.layout = layout
        self.points = points
        self.times = times
        self.word = word
    }

    public static func latest(in journal: String) -> [TraceRecord] {
        var latest: [UUID: TraceRecord] = [:]
        var order: [UUID] = []
        let decoder = JSONDecoder()
        for line in journal.split(whereSeparator: \.isNewline) {
            guard let record = try? decoder.decode(TraceRecord.self, from: Data(line.utf8)) else { continue }
            if latest[record.id] == nil { order.append(record.id) }
            latest[record.id] = record
        }
        return order.compactMap { latest[$0] }
    }
}
