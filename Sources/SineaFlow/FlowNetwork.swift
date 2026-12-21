import CoreML
import SineaCore
import Synchronization

public final class FlowNetwork: Sendable {
    private static let stride = 4
    private static let maximumPoints = 4096
    private static let minimumPoints = 2

    private let model: Mutex<MLModel>

    public init(contentsOf url: URL, computeUnits: MLComputeUnits = .all) throws {
        let configuration = MLModelConfiguration()
        configuration.computeUnits = computeUnits
        model = Mutex(try MLModel(contentsOf: url, configuration: configuration))
    }

    public func logProbabilities(for strokes: [[Point]]) throws -> [[Float]] {
        let points = TraceResampler.resample(strokes.flatMap(\.self))
        guard points.count >= Self.minimumPoints else { return [] }
        return try logProbabilities(forResampled: Array(points.suffix(Self.maximumPoints)))
    }

    private func logProbabilities(forResampled window: [Point]) throws -> [[Float]] {
        let keys = try model.withLock { model in try Self.predictKeys(for: window, with: model) }
        guard let keys, keys.shape.count == 3 else { return [] }
        let classes = keys.shape[2]
        let valid = min(keys.shape[1], Self.frames(covering: window.count))
        return keys.scalars.withUnsafeBufferPointer { scalars in
            (0..<valid).map { frame in Array(scalars[frame * classes..<(frame + 1) * classes]) }
        }
    }

    private static func predictKeys(for window: [Point], with model: MLModel) throws -> MLShapedArray<Float>? {
        let length = max(2 * stride, frames(covering: window.count) * stride)
        let input = try MLMultiArray(shape: [1, NSNumber(value: length), 2], dataType: .float32)
        input.withUnsafeMutableBufferPointer(ofType: Float.self) { buffer, _ in
            for index in 0..<length {
                let point = window[min(index, window.count - 1)]
                buffer[2 * index] = point.x
                buffer[2 * index + 1] = point.y
            }
        }
        let features = try MLDictionaryFeatureProvider(dictionary: ["points": MLFeatureValue(multiArray: input)])
        return try model.prediction(from: features).featureValue(for: "keys")?.multiArrayValue.map(MLShapedArray<Float>.init(converting:))
    }

    private static func frames(covering points: Int) -> Int {
        (points + stride - 1) / stride
    }
}
