import Foundation
import Observation
import SystemConfiguration

@Observable
final class LicenseCenter {
    enum Operation {
        case activating
        case validating
        case deactivating
    }

    static let day: TimeInterval = 86_400
    static let gracePeriod = 14 * day
    static let refreshInterval = Duration.seconds(3_600)
    private static let trialAccount = "trial-start"
    private static let licenseAccount = "license"

    let configuration: LicenseConfiguration?
    private(set) var state = LicenseState.unconfigured
    private(set) var operation: Operation?
    private(set) var failure: String?

    @ObservationIgnored private let keychain: Keychain
    @ObservationIgnored private let client: PolarClient?
    @ObservationIgnored private let machine: String
    @ObservationIgnored private let now: () -> Date
    @ObservationIgnored private var trialStart: Date?
    @ObservationIgnored private var record: LicenseRecord?
    @ObservationIgnored private var remindedAt: Date?
    @ObservationIgnored private var ticking: Task<Void, Never>?

    init(
        configuration: LicenseConfiguration?, keychain: Keychain = .app, session: URLSession = .shared,
        machine: String = LicenseCenter.computerName, now: @escaping () -> Date = Date.init
    ) {
        self.configuration = configuration
        self.keychain = keychain
        self.machine = machine
        self.now = now
        client = configuration.map { PolarClient(api: $0.api, organizationID: $0.organizationID, session: session) }
        guard configuration != nil else { return }
        record = keychain.value(LicenseRecord.self, for: Self.licenseAccount)
        if let start = keychain.value(Date.self, for: Self.trialAccount) {
            trialStart = start
        } else {
            let start = now()
            keychain.set(start, for: Self.trialAccount)
            trialStart = start
        }
        update()
    }

    isolated deinit {
        ticking?.cancel()
    }

    static var computerName: String {
        (SCDynamicStoreCopyComputerName(nil, nil) as String?) ?? "Mac"
    }

    var isConfigured: Bool {
        configuration != nil
    }

    var reminder: String? {
        switch state {
        case .trial(_, let daysLeft): "\(DisplayFormat.counted(daysLeft, "day", "days")) left"
        case .trialExpired: "Trial ended"
        case .unverified: "License not verified"
        case .unconfigured, .licensed: nil
        }
    }

    func start() {
        guard isConfigured, ticking == nil else { return }
        ticking = Task { [weak self] in
            while !Task.isCancelled {
                await self?.refresh()
                try? await Task.sleep(for: Self.refreshInterval)
            }
        }
    }

    func refresh() async {
        update()
        guard let record, operation == nil, now().timeIntervalSince(record.validatedAt) >= Self.day else { return }
        await validate(record, reportsOffline: false)
    }

    func checkNow() async {
        guard let record, operation == nil else { return }
        await validate(record, reportsOffline: true)
    }

    func activate(_ entered: String) async {
        let key = entered.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let client, !key.isEmpty, operation == nil else { return }
        operation = .activating
        failure = nil
        defer { finish() }
        do {
            let activation = try await client.activate(key: key, label: machine)
            store(
                LicenseRecord(
                    key: key, activationID: activation.id, displayKey: activation.licenseKey.displayKey,
                    email: activation.licenseKey.customer?.email, machine: activation.label, validatedAt: now()))
        } catch {
            failure = Self.message(for: error)
        }
    }

    func deactivate() async {
        guard let client, let record, operation == nil else { return }
        operation = .deactivating
        failure = nil
        defer { finish() }
        do {
            try await client.deactivate(key: record.key, activationID: record.activationID)
            forget()
        } catch .notFound {
            forget()
        } catch {
            failure = Self.message(for: error)
        }
    }

    func dailyNotice() -> String? {
        update()
        let notice: String
        switch state {
        case .trialExpired: notice = "Trial ended · click to buy or enter a key"
        case .unverified: notice = "License not verified · click to check"
        case .unconfigured, .trial, .licensed: return nil
        }
        let date = now()
        if let remindedAt, date.timeIntervalSince(remindedAt) < Self.day { return nil }
        remindedAt = date
        return notice
    }

    static func message(for error: PolarError) -> String {
        switch error {
        case .refused:
            "This key can’t be activated on this Mac. It may already be in use on all the Macs it allows, or no longer be valid."
        case .notFound, .invalid: "Sinea doesn’t recognise this key. Check it and try again."
        case .unreachable: "Couldn’t reach the license server. Check your connection and try again."
        case .server(let status): "The license server didn’t respond as expected (\(status)). Try again later."
        }
    }

    private func validate(_ current: LicenseRecord, reportsOffline: Bool) async {
        guard let client else { return }
        operation = .validating
        defer { finish() }
        do {
            let key = try await client.validate(key: current.key, activationID: current.activationID)
            guard key.isGranted else {
                revoke()
                return
            }
            var renewed = current
            renewed.displayKey = key.displayKey
            renewed.email = key.customer?.email ?? current.email
            renewed.validatedAt = now()
            store(renewed)
            failure = nil
        } catch .notFound, .refused {
            revoke()
        } catch {
            if reportsOffline { failure = Self.message(for: error) }
        }
    }

    private func revoke() {
        forget()
        failure = "Your license is no longer valid on this Mac. Enter another key, or manage it in the customer portal."
    }

    private func store(_ license: LicenseRecord) {
        record = license
        keychain.set(license, for: Self.licenseAccount)
    }

    private func forget() {
        record = nil
        keychain.remove(Self.licenseAccount)
    }

    private func finish() {
        operation = nil
        update()
    }

    private func update() {
        let next: LicenseState
        if let configuration, let trialStart {
            let date = now()
            if let record {
                next = date.timeIntervalSince(record.validatedAt) < Self.gracePeriod ? .licensed(record) : .unverified(record)
            } else {
                let ends = trialStart.addingTimeInterval(Double(configuration.trialDays) * Self.day)
                let daysLeft = Int((ends.timeIntervalSince(date) / Self.day).rounded(.up))
                next = daysLeft > 0 ? .trial(ends: ends, daysLeft: daysLeft) : .trialExpired(ended: ends)
            }
        } else {
            next = .unconfigured
        }
        if next != state { state = next }
    }
}
