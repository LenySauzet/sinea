import Foundation

nonisolated struct PolarLicenseKey: Decodable, Equatable, Sendable {
    struct Customer: Decodable, Equatable, Sendable {
        var email: String?
        var name: String?
    }

    struct Activation: Decodable, Equatable, Sendable {
        let id: String
    }

    let id: String
    let displayKey: String
    let status: String
    var customer: Customer?
    var activation: Activation?

    var isGranted: Bool {
        status == "granted"
    }
}
