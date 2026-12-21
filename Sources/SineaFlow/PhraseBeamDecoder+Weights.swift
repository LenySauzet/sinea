extension PhraseBeamDecoder {
    public struct Weights: Sendable, Codable, Equatable {
        public var language: Float = 0.8
        public var wordBonus: Float = 1.0
        public var lookahead: Float = 0.5
        public var beamWidth = 48
        public var pruning: Float = -15
        public var livePruning: Float = -12
        public var temperature: Float = 1

        public init() {}

        public init(from decoder: any Decoder) throws {
            let values = try decoder.container(keyedBy: CodingKeys.self)
            let defaults = Weights()
            language = try values.decodeIfPresent(Float.self, forKey: .language) ?? defaults.language
            wordBonus = try values.decodeIfPresent(Float.self, forKey: .wordBonus) ?? defaults.wordBonus
            lookahead = try values.decodeIfPresent(Float.self, forKey: .lookahead) ?? defaults.lookahead
            beamWidth = try values.decodeIfPresent(Int.self, forKey: .beamWidth) ?? defaults.beamWidth
            pruning = try values.decodeIfPresent(Float.self, forKey: .pruning) ?? defaults.pruning
            livePruning = try values.decodeIfPresent(Float.self, forKey: .livePruning) ?? defaults.livePruning
            temperature = try values.decodeIfPresent(Float.self, forKey: .temperature) ?? defaults.temperature
        }
    }
}
