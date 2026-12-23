import Foundation

nonisolated struct PolarLicenseKey: Decodable, Equatable, Sendable {
    struct Customer: Decodable, Equatable, Sendable {
        var email: String?
    }

    let id: String
    let displayKey: String
    let status: String
    var customer: Customer?

    var isGranted: Bool {
        status == "granted"
    }
}
