import Foundation

nonisolated struct LicenseConfiguration: Sendable {
    static let defaultTrialDays = 14
    static let polarAPI = URL(string: "https://api.polar.sh")!
    static let polarSandboxAPI = URL(string: "https://sandbox-api.polar.sh")!

    let organizationID: String
    let trialDays: Int
    let purchaseURL: URL?
    let portalURL: URL?
    let api: URL

    init(organizationID: String, trialDays: Int = defaultTrialDays, purchaseURL: URL? = nil, portalURL: URL? = nil, api: URL = polarAPI) {
        self.organizationID = organizationID
        self.trialDays = trialDays
        self.purchaseURL = purchaseURL
        self.portalURL = portalURL
        self.api = api
    }

    init?(info: [String: Any]) {
        guard let organization = (info["SineaPolarOrganizationID"] as? String)?.trimmingCharacters(in: .whitespaces),
            !organization.isEmpty
        else { return nil }
        let days = (info["SineaTrialDays"] as? Int) ?? (info["SineaTrialDays"] as? String).flatMap { Int($0) }
        self.init(
            organizationID: organization,
            trialDays: days.map { max(0, $0) } ?? Self.defaultTrialDays,
            purchaseURL: (info["SineaPurchaseURL"] as? String).flatMap { URL(string: $0) },
            portalURL: (info["SineaCustomerPortalURL"] as? String).flatMap { URL(string: $0) },
            api: (info["SineaPolarSandbox"] as? Bool) == true || (info["SineaPolarSandbox"] as? String) == "1"
                ? Self.polarSandboxAPI : Self.polarAPI)
    }
}
