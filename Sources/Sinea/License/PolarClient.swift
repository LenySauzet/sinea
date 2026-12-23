import Foundation

nonisolated struct PolarClient: Sendable {
    static let apiVersion = "2026-10"

    let api: URL
    let organizationID: String
    var session: URLSession = .shared

    @concurrent
    func activate(key: String, label: String) async throws(PolarError) -> PolarActivation {
        try await send("activate", ["key": key, "organization_id": organizationID, "label": label])
    }

    @concurrent
    func validate(key: String, activationID: String) async throws(PolarError) -> PolarLicenseKey {
        try await send("validate", ["key": key, "organization_id": organizationID, "activation_id": activationID])
    }

    @concurrent
    func deactivate(key: String, activationID: String) async throws(PolarError) {
        _ = try await response(to: "deactivate", ["key": key, "organization_id": organizationID, "activation_id": activationID])
    }

    func request(_ action: String, _ body: [String: String]) -> URLRequest {
        var request = URLRequest(url: api.appending(path: "v1/customer-portal/license-keys/\(action)"))
        request.httpMethod = "POST"
        request.timeoutInterval = 20
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue(Self.apiVersion, forHTTPHeaderField: "Polar-Version")
        request.httpBody = try? JSONSerialization.data(withJSONObject: body, options: [.sortedKeys])
        return request
    }

    private func send<Value: Decodable>(_ action: String, _ body: [String: String]) async throws(PolarError) -> Value {
        let data = try await response(to: action, body)
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        do {
            return try decoder.decode(Value.self, from: data)
        } catch {
            throw .server(200)
        }
    }

    private func response(to action: String, _ body: [String: String]) async throws(PolarError) -> Data {
        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: request(action, body))
        } catch {
            throw .unreachable
        }
        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        switch status {
        case 200..<300: return data
        case 403: throw .refused
        case 404: throw .notFound
        case 400, 422: throw .invalid
        default: throw .server(status)
        }
    }
}
