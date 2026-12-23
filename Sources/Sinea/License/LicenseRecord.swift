import Foundation

nonisolated struct LicenseRecord: Codable, Equatable, Sendable {
    let key: String
    let activationID: String
    var displayKey: String
    var email: String?
    var machine: String
    var validatedAt: Date
}
