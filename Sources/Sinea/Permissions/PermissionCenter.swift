import AppKit
import Observation
import ServiceManagement
import SineaAssist
import SineaCore

@Observable
final class PermissionCenter {
    static let watchInterval = Duration.seconds(1)
    static let watchLimit = Duration.seconds(180)
    private static let askedKey = "askedCapabilities"

    private(set) var statuses: [Capability: CapabilityStatus] = [:]
    private(set) var watched: Set<Capability> = []
    private(set) var loginItemError: String?
    private(set) var launchesAtLogin = false

    @ObservationIgnored private let settings: SettingsStore
    @ObservationIgnored private let probe: PermissionProbe
    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private var watching: Task<Void, Never>?
    @ObservationIgnored private var observers: [any NSObjectProtocol] = []

    init(settings: SettingsStore, probe: PermissionProbe = .live, defaults: UserDefaults = .standard) {
        self.settings = settings
        self.probe = probe
        self.defaults = defaults
        refresh()
    }

    isolated deinit {
        watching?.cancel()
        observers.forEach(NotificationCenter.default.removeObserver)
    }

    var operatingSystem: OperatingSystemVersion {
        probe.operatingSystem
    }

    var assistant: AssistAvailability {
        probe.assistant()
    }

    var accessibilityPaneName: String {
        SystemSettingsPane.accessibility.name(on: probe.operatingSystem)
    }

    func paneLocation(for capability: Capability) -> String? {
        capability.pane?.location(on: probe.operatingSystem)
    }

    var attention: Capability? {
        let candidates: [Capability] =
            [.pasting, .trackpadContacts]
            + (settings.tracesPhrases && DecoderStore.supportsFlow(language: settings.language, layout: settings.layout)
                ? [.wholeSentenceModel] : [])
        return candidates.first { if case .denied = status(of: $0) { true } else { false } }
    }

    func status(of capability: Capability) -> CapabilityStatus {
        statuses[capability] ?? .unknown
    }

    func hasAsked(_ capability: Capability) -> Bool {
        askedCapabilities.contains(capability.rawValue)
    }

    func startObserving() {
        guard observers.isEmpty else { return }
        let center = NotificationCenter.default
        observers = [
            center.addObserver(forName: NSApplication.didBecomeActiveNotification, object: nil, queue: .main) { [weak self] _ in
                MainActor.assumeIsolated { self?.refresh() }
            },
            center.addObserver(forName: NSWindow.didBecomeKeyNotification, object: nil, queue: .main) { [weak self] notification in
                let isPanel = notification.object is NSPanel
                MainActor.assumeIsolated { if !isPanel { self?.refresh() } }
            },
        ]
    }

    func refresh() {
        for capability in Capability.allCases { update(capability) }
    }

    @discardableResult
    func check(_ capability: Capability) -> CapabilityStatus {
        update(capability)
        return status(of: capability)
    }

    func request(_ capability: Capability) {
        guard !check(capability).isGranted else { return }
        if capability.hasSystemPrompt, !hasAsked(capability) {
            markAsked(capability)
            switch capability {
            case .pasting: probe.requestPostEvents()
            default: probe.requestAccessibilityTrust()
            }
        }
        watch(capability)
    }

    func resolve(_ capability: Capability) {
        guard !check(capability).isGranted else { return }
        if capability.hasSystemPrompt, !hasAsked(capability) {
            request(capability)
        } else {
            openSystemSettings(for: capability)
        }
    }

    func openSystemSettings(for capability: Capability) {
        guard let pane = capability.pane else { return }
        probe.open(pane)
        watch(capability)
    }

    func open(_ pane: SystemSettingsPane) {
        probe.open(pane)
    }

    func setLaunchesAtLogin(_ enabled: Bool) {
        do {
            try probe.setLoginItem(enabled)
            loginItemError = nil
        } catch {
            loginItemError = error.localizedDescription
        }
        update(.loginItem)
        if case .denied(let reason) = status(of: .loginItem), enabled {
            loginItemError = reason
        }
    }

    func availability(of feature: Feature) -> FeatureAvailability {
        switch feature {
        case .wholeSentence:
            guard DecoderStore.supportsFlow(language: settings.language, layout: settings.layout) else {
                return .unavailable(reason: "Available in French with the AZERTY layout.")
            }
            return status(of: .wholeSentenceModel).reason.map { .unavailable(reason: $0) } ?? .available
        case .recordPhrases:
            guard settings.learnsFromWriting else {
                return .unavailable(reason: "Practice needs saved traces")
            }
            guard probe.hasPhrasePrompts(settings.language) else {
                return .unavailable(reason: "Practice is in French for now")
            }
            return .available
        case .cleanUp:
            return status(of: .cleanUp).reason.map { .unavailable(reason: $0) } ?? .available
        }
    }

    private var askedCapabilities: [String] {
        defaults.stringArray(forKey: Self.askedKey) ?? []
    }

    private func markAsked(_ capability: Capability) {
        defaults.set(askedCapabilities + [capability.rawValue], forKey: Self.askedKey)
    }

    private func update(_ capability: Capability) {
        let status = probeStatus(of: capability)
        if statuses[capability] != status { statuses[capability] = status }
        if status.isGranted, watched.contains(capability) { watched.remove(capability) }
        if watched.isEmpty {
            watching?.cancel()
            watching = nil
        }
    }

    private func watch(_ capability: Capability) {
        guard !status(of: capability).isGranted else { return }
        watched.insert(capability)
        guard watching == nil else { return }
        watching = Task { [weak self] in
            let deadline = ContinuousClock.now + Self.watchLimit
            while ContinuousClock.now < deadline {
                try? await Task.sleep(for: Self.watchInterval)
                guard !Task.isCancelled, let self else { return }
                for capability in watched { update(capability) }
                if watched.isEmpty { return }
            }
            self?.watched = []
            self?.watching = nil
        }
    }

    private func probeStatus(of capability: Capability) -> CapabilityStatus {
        let pane = capability.pane.map { $0.location(on: probe.operatingSystem) } ?? ""
        switch capability {
        case .pasting:
            return probe.canPostEvents() ? .granted : .denied(reason: "Sinea is not allowed in \(pane).")
        case .selectionImport, .pointerControl:
            return probe.isAccessibilityTrusted() ? .granted : .denied(reason: "Sinea is not allowed in \(pane).")
        case .trackpadContacts:
            switch probe.trackpadCount() {
            case nil: return .denied(reason: "This version of macOS no longer exposes trackpad contacts to Sinea.")
            case 0: return .notApplicable(reason: "No trackpad is connected.")
            default: return .granted
            }
        case .cleanUp:
            switch probe.assistant() {
            case .available: return .granted
            case .deviceNotEligible: return .notApplicable(reason: "This Mac does not support Apple Intelligence.")
            case .turnedOff: return .denied(reason: "Turn on Apple Intelligence in System Settings.")
            case .modelNotReady: return .denied(reason: "Apple Intelligence is still getting ready. Try again later.")
            case .unknown: return .unknown
            }
        case .wholeSentenceModel:
            return probe.hasFlowModel() ? .granted : .denied(reason: "The sentence model isn’t installed in this build.")
        case .loginItem:
            let status = probe.loginItemStatus()
            let launches = status == .enabled || status == .requiresApproval
            if launchesAtLogin != launches { launchesAtLogin = launches }
            return Self.loginItemStatus(status, location: pane)
        }
    }

    static func loginItemStatus(_ status: SMAppService.Status, location: String) -> CapabilityStatus {
        switch status {
        case .enabled: .granted
        case .requiresApproval: .denied(reason: "Allow Sinea in System Settings › \(location) to open it at login.")
        case .notFound: .denied(reason: "macOS cannot find Sinea’s login item. Move Sinea to the Applications folder, then try again.")
        case .notRegistered: .notApplicable(reason: "Sinea does not open at login.")
        @unknown default: .unknown
        }
    }
}
