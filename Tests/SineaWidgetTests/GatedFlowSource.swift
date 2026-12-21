import Foundation
import SineaCore
import SineaFlow
import Synchronization

@testable import Sinea

nonisolated final class GatedFlowSource: FlowSource {
    private final class Call: Sendable {
        let strokes: [[Point]]
        let gate = DispatchSemaphore(value: 0)
        let reading = Mutex(FlowReading.empty)

        init(strokes: [[Point]]) {
            self.strokes = strokes
        }
    }

    private let calls = Mutex<[Call]>([])
    private let started = DispatchSemaphore(value: 0)

    var readStrokes: [[[Point]]] {
        calls.withLock { $0.map(\.strokes) }
    }

    func read(_ strokes: [[Point]], before context: [String], finishing: Bool) throws -> FlowReading {
        let call = Call(strokes: strokes)
        calls.withLock { $0.append(call) }
        started.signal()
        call.gate.wait()
        return call.reading.withLock { $0 }
    }

    func nextReadStarted() async {
        await withCheckedContinuation { continuation in
            DispatchQueue.global().async { [started] in
                started.wait()
                continuation.resume()
            }
        }
    }

    func release(_ index: Int, with reading: FlowReading = .empty) {
        let call = calls.withLock { $0[index] }
        call.reading.withLock { $0 = reading }
        call.gate.signal()
    }

    static func phrase(_ words: String...) -> FlowReading {
        FlowReading(candidates: [FlowCandidate(words: words, score: 0)], pendingLetters: "")
    }

    static func pending(_ letters: String) -> FlowReading {
        FlowReading(candidates: [], pendingLetters: letters)
    }
}
