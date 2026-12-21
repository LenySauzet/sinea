struct ProgressFact: Equatable, Identifiable {
    let value: String
    var unit: String?
    let label: String

    var id: String { label }
}
