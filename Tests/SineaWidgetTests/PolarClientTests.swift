import Foundation
import Testing

@testable import Sinea

struct PolarClientTests {
    @Test func activationPostsKeyOrganizationAndLabel() async throws {
        let (client, host) = PolarStub.client { _ in PolarStub.Reply(status: 200, body: PolarFixture.activated) }
        defer { PolarStub.remove(host) }
        let activation = try await client.activate(key: "SINEA-KEY", label: "Léa’s MacBook Pro")
        let sent = try #require(PolarStub.sent(to: host).first)
        #expect(sent.path == "/v1/customer-portal/license-keys/activate")
        #expect(sent.body == ["key": "SINEA-KEY", "organization_id": "org-1", "label": "Léa’s MacBook Pro"])
        #expect(sent.headers["Content-Type"] == "application/json")
        #expect(sent.headers["Polar-Version"] == PolarClient.apiVersion)
        #expect(sent.headers["Authorization"] == nil)
        #expect(activation.id == "a7d3f2c4-1111-4c3b-9a55-0f8e2d1c6b70")
        #expect(activation.label == "Léa’s MacBook Pro")
        #expect(activation.licenseKey.displayKey == "****-ABCDE")
        #expect(activation.licenseKey.customer?.email == "lea.martin@example.com")
        #expect(activation.licenseKey.isGranted)
    }

    @Test func validationSendsTheActivationAndDecodesTheKey() async throws {
        let (client, host) = PolarStub.client { _ in PolarStub.Reply(status: 200, body: PolarFixture.validated) }
        defer { PolarStub.remove(host) }
        let key = try await client.validate(key: "SINEA-KEY", activationID: "act-1")
        let sent = try #require(PolarStub.sent(to: host).first)
        #expect(sent.path == "/v1/customer-portal/license-keys/validate")
        #expect(sent.body == ["key": "SINEA-KEY", "organization_id": "org-1", "activation_id": "act-1"])
        #expect(key.status == "granted" && key.displayKey == "****-ABCDE")
        #expect(key.activation?.id == "a7d3f2c4-1111-4c3b-9a55-0f8e2d1c6b70")
    }

    @Test func deactivationAcceptsAnEmptyReply() async throws {
        let (client, host) = PolarStub.client { _ in PolarStub.Reply(status: 204, body: "") }
        defer { PolarStub.remove(host) }
        try await client.deactivate(key: "SINEA-KEY", activationID: "act-1")
        let sent = try #require(PolarStub.sent(to: host).first)
        #expect(sent.path == "/v1/customer-portal/license-keys/deactivate")
        #expect(sent.body == ["key": "SINEA-KEY", "organization_id": "org-1", "activation_id": "act-1"])
    }

    @Test(arguments: [
        (403, PolarError.refused), (404, .notFound), (422, .invalid), (400, .invalid), (500, .server(500)), (0, .unreachable),
    ])
    func failuresMapToErrors(status: Int, expected: PolarError) async {
        let body = status == 403 ? PolarFixture.refused : PolarFixture.notFound
        let (client, host) = PolarStub.client { _ in PolarStub.Reply(status: status, body: body) }
        defer { PolarStub.remove(host) }
        await #expect(throws: expected) { try await client.activate(key: "SINEA-KEY", label: "Mac") }
    }

    @Test func malformedReplyIsAServerError() async {
        let (client, host) = PolarStub.client { _ in PolarStub.Reply(status: 200, body: "{}") }
        defer { PolarStub.remove(host) }
        await #expect(throws: PolarError.server(200)) { try await client.validate(key: "SINEA-KEY", activationID: "act-1") }
    }
}
