public struct PhraseWeights: Sendable {
    public var trace: Float = 1
    public var language: Float = 1.6
    public var wordBonus: Float = -3
    public var referenceLength: Float = 2.5
    public var gapCost: Float = 0.6
    public var liftCrossing: Float = 6
    public var gapStraightness: Float = 1.1
    public var maximumGap: Float = 7
    public var step: Float = 0.45
    public var maximumWordLength: Float = 18
    public var beamWidth = 24
    public var candidatesPerSegment = 8

    public static let standard = PhraseWeights()
}
