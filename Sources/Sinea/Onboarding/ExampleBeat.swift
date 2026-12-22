enum ExampleBeat: Int, CaseIterable, Identifiable {
    case tap
    case hold
    case slide

    var id: Self { self }

    var number: Int { rawValue + 1 }

    var title: String {
        switch self {
        case .tap: "Tap the first letter"
        case .hold: "Tap again and keep your finger down"
        case .slide: "Slide through the other letters, then lift"
        }
    }
}
