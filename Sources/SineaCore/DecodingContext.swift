public struct DecodingContext: Sendable {
    public var previousWord: String?
    public var personal: PersonalModel
    public var followsElision: Bool

    public init(previousWord: String? = nil, personal: PersonalModel = PersonalModel(), followsElision: Bool = false) {
        self.previousWord = previousWord
        self.personal = personal
        self.followsElision = followsElision
    }

    func admits(_ word: String) -> Bool {
        !followsElision || Lexicon.acceptsElision(word)
    }
}
