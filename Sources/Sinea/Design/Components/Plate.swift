import Foundation

nonisolated enum Plate: String, CaseIterable, Sendable {
    case home
    case insights
    case practice
    case dictionary
    case snippets

    var mood: Mood {
        switch self {
        case .home: .ink
        case .insights: .dawn
        case .practice: .ember
        case .dictionary: .tide
        case .snippets: .dusk
        }
    }

    var motif: Motif {
        switch self {
        case .home: .loops
        case .insights: .halo
        case .practice: .waves
        case .dictionary: .weave
        case .snippets: .dune
        }
    }

    func photoURL(in bundle: Bundle) -> URL? {
        bundle.url(forResource: rawValue, withExtension: "jpg", subdirectory: "Plates")
    }
}
