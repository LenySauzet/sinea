enum ExampleBeat: Int, CaseIterable, Identifiable {
    case press
    case slide

    var id: Self { self }

    var number: Int { rawValue + 1 }

    var title: String {
        switch self {
        case .press: "Tap the first letter twice, keeping your finger down"
        case .slide: "Slide through the letters, then lift"
        }
    }
}
