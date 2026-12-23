import Foundation

nonisolated struct PolarActivation: Decodable, Equatable, Sendable {
    let id: String
    let label: String
    let licenseKey: PolarLicenseKey
}
