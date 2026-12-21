public struct DecoderWeights: Sendable {
    public var location: Float = 1 / (0.3 * 0.3)
    public var shape: Float = 50
    public var length: Float = 1
    public var frequency: Float = 0.55
    public var familiarity: Float = 1.4
    public var affinity: Float = 1.2
    public var endpointRadius: Float = 0.95
    public var maximumLocationDistance: Float = 1.6
    public var rememberedReach: Float = 0.5

    public static let standard = DecoderWeights()
}
