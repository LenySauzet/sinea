import SineaCore
import SineaFlow

nonisolated protocol FlowSource: AnyObject, Sendable {
    func read(_ strokes: [[Point]], before context: [String], finishing: Bool) throws -> FlowReading
}

extension FlowRecognizer: FlowSource {}
