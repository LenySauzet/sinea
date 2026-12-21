public struct TextEdit: Sendable, Equatable {
    public var deleting: Int
    public var inserting: String

    public init(deleting: Int = 0, inserting: String) {
        self.deleting = deleting
        self.inserting = inserting
    }
}
