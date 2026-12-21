import SineaCore
import SineaFlow

final class FlowReader {
    let source: any FlowSource
    var onReading: (FlowReading) -> Void = { _ in }
    private var reading: Task<Void, Never>?
    private var pending: (strokes: [[Point]], context: [String])?
    private var generation = 0

    init(source: any FlowSource) {
        self.source = source
    }

    func track(_ strokes: [[Point]], after context: [String]) {
        pending = (strokes, context)
        guard reading == nil else { return }
        readPending()
    }

    func finish(_ strokes: [[Point]], after context: [String]) async -> FlowReading {
        cancel()
        return await Self.read(source, strokes, context, finishing: true)
    }

    func cancel() {
        generation += 1
        pending = nil
        reading?.cancel()
        reading = nil
    }

    private func readPending() {
        guard let (strokes, context) = pending else { return }
        pending = nil
        let generation = generation
        reading = Task { [source] in
            let result = await Self.read(source, strokes, context, finishing: false)
            guard generation == self.generation else { return }
            self.reading = nil
            self.onReading(result)
            self.readPending()
        }
    }

    @concurrent
    private nonisolated static func read(_ source: any FlowSource, _ strokes: [[Point]], _ context: [String], finishing: Bool) async
        -> FlowReading
    {
        (try? source.read(strokes, before: context, finishing: finishing)) ?? .empty
    }
}
