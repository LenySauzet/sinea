import Foundation
import Testing

@testable import Sinea

@Suite(.serialized)
final class LicenseCenterTests {
    private let keychain = Keychain(service: "app.sinea.keyboard.tests.\(UUID().uuidString)")
    private var apis: [URL] = []
    private var now = Date(timeIntervalSince1970: 1_800_000_000)
    private let replies = Replies()

    deinit {
        keychain.removeAll()
        apis.forEach(PolarStub.remove)
    }

    private func center(trialDays: Int = 14) -> LicenseCenter {
        let (api, session) = PolarStub.serve { [replies] sent in replies.reply(to: sent) }
        apis.append(api)
        let configuration = LicenseConfiguration(
            organizationID: "org-1", trialDays: trialDays, purchaseURL: URL(string: "https://sinea.app/buy"), api: api)
        return LicenseCenter(configuration: configuration, keychain: keychain, session: session, machine: "Léa’s MacBook Pro") {
            [unowned self] in now
        }
    }

    private func reply(_ action: String, _ status: Int, _ body: String = "") {
        replies.set(PolarStub.Reply(status: status, body: body), for: action)
    }

    private func requests(_ action: String) -> Int {
        apis.flatMap(PolarStub.sent(to:)).filter { $0.path.hasSuffix(action) }.count
    }

    private func pass(days: Double) {
        now = now.addingTimeInterval(days * LicenseCenter.day)
    }

    @Test func unconfiguredLicensingStaysOutOfTheWay() async {
        let license = LicenseCenter(configuration: nil, keychain: keychain)
        license.start()
        await license.refresh()
        #expect(license.state == .unconfigured && !license.isConfigured)
        #expect(license.reminder == nil && license.dailyNotice() == nil)
        #expect(keychain.value(Date.self, for: "trial-start") == nil)
    }

    @Test func trialCountsDownThenEnds() {
        let license = center()
        let ends = now.addingTimeInterval(14 * LicenseCenter.day)
        #expect(license.state == .trial(ends: ends, daysLeft: 14))
        #expect(license.reminder == "14 days left")
        pass(days: 13.2)
        _ = license.dailyNotice()
        #expect(license.state == .trial(ends: ends, daysLeft: 1))
        #expect(license.reminder == "1 day left")
        pass(days: 0.8)
        #expect(license.dailyNotice() == "Trial ended · click to buy or enter a key")
        #expect(license.state == .trialExpired(ended: ends) && license.reminder == "Trial ended")
    }

    @Test func trialStartSurvivesARelaunch() {
        let first = center()
        pass(days: 20)
        let second = center()
        #expect(first.state != second.state)
        #expect(second.state == .trialExpired(ended: now.addingTimeInterval(-6 * LicenseCenter.day)))
    }

    @Test func expiredTrialRemindsOncePerDay() {
        let license = center(trialDays: 0)
        #expect(license.dailyNotice() != nil)
        pass(days: 0.5)
        #expect(license.dailyNotice() == nil)
        pass(days: 0.6)
        #expect(license.dailyNotice() != nil)
    }

    @Test func activationLicensesThisMac() async throws {
        let license = center()
        reply("activate", 200, PolarFixture.activated)
        await license.activate("  SINEA-1A2B3C4D-5E6F-7A8B-9C0D-ABCDE \n")
        let record = LicenseRecord(
            key: "SINEA-1A2B3C4D-5E6F-7A8B-9C0D-ABCDE", activationID: "a7d3f2c4-1111-4c3b-9a55-0f8e2d1c6b70", displayKey: "****-ABCDE",
            email: "lea.martin@example.com", machine: "Léa’s MacBook Pro", validatedAt: now)
        #expect(license.state == .licensed(record))
        #expect(license.failure == nil && license.operation == nil && license.reminder == nil)
        #expect(keychain.value(LicenseRecord.self, for: "license") == record)
        let sent = try #require(apis.flatMap(PolarStub.sent(to:)).first)
        #expect(sent.body["label"] == "Léa’s MacBook Pro" && sent.body["key"] == "SINEA-1A2B3C4D-5E6F-7A8B-9C0D-ABCDE")
        #expect(center().state == .licensed(record))
    }

    @Test func refusedActivationExplainsWhy() async {
        let license = center()
        reply("activate", 403, PolarFixture.refused)
        await license.activate("SINEA-KEY")
        #expect(license.failure == LicenseCenter.message(for: .refused))
        #expect(license.state == .trial(ends: now.addingTimeInterval(14 * LicenseCenter.day), daysLeft: 14))
        reply("activate", 0)
        await license.activate("SINEA-KEY")
        #expect(license.failure == LicenseCenter.message(for: .unreachable))
    }

    @Test func validatesAtMostOnceADay() async {
        let license = center()
        reply("activate", 200, PolarFixture.activated)
        reply("validate", 200, PolarFixture.validated)
        await license.activate("SINEA-KEY")
        pass(days: 0.5)
        await license.refresh()
        #expect(requests("validate") == 0)
        pass(days: 0.6)
        await license.refresh()
        #expect(requests("validate") == 1)
        await license.refresh()
        #expect(requests("validate") == 1)
    }

    @Test func offlineGracePeriodThenUnverified() async {
        let license = center()
        reply("activate", 200, PolarFixture.activated)
        await license.activate("SINEA-KEY")
        reply("validate", 0)
        pass(days: 13)
        await license.refresh()
        guard case .licensed = license.state else { Issue.record("expected licensed, got \(license.state)"); return }
        #expect(license.failure == nil)
        pass(days: 1.5)
        await license.refresh()
        guard case .unverified = license.state else { Issue.record("expected unverified, got \(license.state)"); return }
        #expect(license.reminder == "License not verified")
        #expect(license.dailyNotice() == "License not verified · click to check")
        await license.checkNow()
        #expect(license.failure == LicenseCenter.message(for: .unreachable))
        reply("validate", 200, PolarFixture.validated)
        await license.checkNow()
        guard case .licensed(let record) = license.state else { Issue.record("expected licensed, got \(license.state)"); return }
        #expect(record.validatedAt == now && license.failure == nil)
    }

    @Test(arguments: [(404, PolarFixture.notFound), (200, PolarFixture.revoked)])
    func revokedKeyFallsBackToTheTrial(status: Int, body: String) async {
        let license = center()
        reply("activate", 200, PolarFixture.activated)
        await license.activate("SINEA-KEY")
        reply("validate", status, body)
        pass(days: 20)
        await license.refresh()
        #expect(license.state == .trialExpired(ended: now.addingTimeInterval(-6 * LicenseCenter.day)))
        #expect(license.failure != nil)
        #expect(keychain.value(LicenseRecord.self, for: "license") == nil)
    }

    @Test func deactivationFreesThisMac() async {
        let license = center()
        reply("activate", 200, PolarFixture.activated)
        await license.activate("SINEA-KEY")
        reply("deactivate", 0)
        await license.deactivate()
        guard case .licensed = license.state else { Issue.record("expected licensed, got \(license.state)"); return }
        #expect(license.failure == LicenseCenter.message(for: .unreachable))
        reply("deactivate", 204)
        await license.deactivate()
        #expect(license.state == .trial(ends: now.addingTimeInterval(14 * LicenseCenter.day), daysLeft: 14))
        #expect(keychain.value(LicenseRecord.self, for: "license") == nil && license.failure == nil)
        #expect(keychain.value(Date.self, for: "trial-start") != nil)
    }

    @Test func configurationNeedsAnOrganization() {
        #expect(LicenseConfiguration(info: [:]) == nil)
        #expect(LicenseConfiguration(info: ["SineaPolarOrganizationID": "  "]) == nil)
        let configured = LicenseConfiguration(info: [
            "SineaPolarOrganizationID": "org-1", "SineaTrialDays": "7", "SineaPurchaseURL": "https://sinea.app/buy",
            "SineaPolarSandbox": "1",
        ])
        #expect(configured?.organizationID == "org-1" && configured?.trialDays == 7)
        #expect(configured?.purchaseURL?.absoluteString == "https://sinea.app/buy" && configured?.portalURL == nil)
        #expect(configured?.api == LicenseConfiguration.polarSandboxAPI)
        #expect(LicenseConfiguration(info: ["SineaPolarOrganizationID": "org-1"])?.trialDays == 14)
        #expect(LicenseConfiguration(info: ["SineaPolarOrganizationID": "org-1"])?.api == LicenseConfiguration.polarAPI)
    }
}
