import Foundation

nonisolated enum PolarError: Error, Equatable {
    case refused
    case notFound
    case invalid
    case unreachable
    case server(Int)
}
