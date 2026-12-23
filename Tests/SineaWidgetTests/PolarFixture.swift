import Foundation

nonisolated enum PolarFixture {
    static let validated = """
        {
          "id": "8c1f6a52-9a43-4f0e-a2f5-3d4bb7e10a11",
          "created_at": "2026-12-01T09:00:00.000000Z",
          "modified_at": null,
          "organization_id": "org-1",
          "customer_id": "992fae2a-2a17-4b7a-8d9e-e287cf90131b",
          "customer": {
            "id": "992fae2a-2a17-4b7a-8d9e-e287cf90131b",
            "email": "lea.martin@example.com",
            "name": "Léa Martin",
            "email_verified": true,
            "metadata": {}
          },
          "member_id": null,
          "member": null,
          "benefit_id": "b-1",
          "key": "SINEA-1A2B3C4D-5E6F-7A8B-9C0D-ABCDE",
          "display_key": "****-ABCDE",
          "status": "granted",
          "limit_activations": 3,
          "usage": 0,
          "limit_usage": null,
          "validations": 4,
          "last_validated_at": "2026-12-20T09:00:00.000000Z",
          "expires_at": null,
          "activation": {
            "id": "a7d3f2c4-1111-4c3b-9a55-0f8e2d1c6b70",
            "license_key_id": "8c1f6a52-9a43-4f0e-a2f5-3d4bb7e10a11",
            "label": "Léa’s MacBook Pro",
            "meta": {},
            "created_at": "2026-12-01T09:00:00.000000Z",
            "modified_at": null
          }
        }
        """

    static let revoked = validated.replacingOccurrences(of: "\"granted\"", with: "\"revoked\"")

    static let activated = """
        {
          "id": "a7d3f2c4-1111-4c3b-9a55-0f8e2d1c6b70",
          "license_key_id": "8c1f6a52-9a43-4f0e-a2f5-3d4bb7e10a11",
          "label": "Léa’s MacBook Pro",
          "meta": {},
          "created_at": "2026-12-01T09:00:00.000000Z",
          "modified_at": null,
          "license_key": {
            "id": "8c1f6a52-9a43-4f0e-a2f5-3d4bb7e10a11",
            "organization_id": "org-1",
            "customer_id": "992fae2a-2a17-4b7a-8d9e-e287cf90131b",
            "customer": { "id": "992fae2a-2a17-4b7a-8d9e-e287cf90131b", "email": "lea.martin@example.com", "name": "Léa Martin" },
            "benefit_id": "b-1",
            "key": "SINEA-1A2B3C4D-5E6F-7A8B-9C0D-ABCDE",
            "display_key": "****-ABCDE",
            "status": "granted",
            "limit_activations": 3,
            "usage": 0,
            "limit_usage": null,
            "validations": 0,
            "last_validated_at": null,
            "expires_at": null
          }
        }
        """

    static let refused = #"{"error": "NotPermitted", "detail": "License key activation limit already reached"}"#
    static let notFound = #"{"error": "ResourceNotFound", "detail": "Not found"}"#
}
