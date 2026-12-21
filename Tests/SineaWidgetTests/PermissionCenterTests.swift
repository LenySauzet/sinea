import Foundation
import ServiceManagement
import SineaAssist
import SineaCore
import Testing

@testable import Sinea

final class PermissionCenterTests {
    private final class FakeSystem {
        var canPostEvents = false
        var isTrusted = false
        var postEventRequests = 0
        var trustRequests = 0
        var opened: [SystemSettingsPane] = []
        var trackpads: Int? = 1
        var assistant = AssistAvailability.available
        var hasFlowModel = true
        var loginItem = SMAppService.Status.notRegistered
        var loginItemFailure: (any Error)?
        var loginItemNeedsApproval = false
        var version = OperatingSystemVersion(majorVersion: 26, minorVersion: 2, patchVersion: 0)
    }

    private struct Refusal: LocalizedError {
        var errorDescription: String? { "Operation not permitted" }
    }

    private let system = FakeSystem()
    let defaults = MemoryDefaults()
    let settings: SettingsStore

    init() {
        settings = SettingsStore(defaults: MemoryDefaults())
    }

    private func makeCenter() -> PermissionCenter {
        let system = system
        let probe = PermissionProbe(
            canPostEvents: { system.canPostEvents },
            requestPostEvents: { system.postEventRequests += 1 },
            isAccessibilityTrusted: { system.isTrusted },
            requestAccessibilityTrust: { system.trustRequests += 1 },
            trackpadCount: { system.trackpads },
            assistant: { system.assistant },
            hasFlowModel: { system.hasFlowModel },
            hasPhrasePrompts: { $0 == .french },
            loginItemStatus: { system.loginItem },
            setLoginItem: { enabled in
                if let failure = system.loginItemFailure { throw failure }
                system.loginItem = enabled ? (system.loginItemNeedsApproval ? .requiresApproval : .enabled) : .notRegistered
            },
            open: { system.opened.append($0) },
            operatingSystem: system.version
        )
        return PermissionCenter(settings: settings, probe: probe, defaults: defaults)
    }

    @Test func readsEveryCapabilityFromTheSystem() {
        system.isTrusted = true
        system.assistant = .turnedOff
        system.trackpads = 0
        let center = makeCenter()
        #expect(center.status(of: .pasting) == .denied(reason: "Sinea is not allowed in Privacy & Security › Accessibility."))
        #expect(center.status(of: .selectionImport) == .granted)
        #expect(center.status(of: .pointerControl) == .granted)
        #expect(center.status(of: .trackpadContacts) == .notApplicable(reason: "No trackpad is connected."))
        #expect(center.status(of: .cleanUp) == .denied(reason: "Turn on Apple Intelligence in System Settings."))
        #expect(center.status(of: .wholeSentenceModel) == .granted)
        #expect(center.status(of: .loginItem).reason == "Sinea does not open at login.")
    }

    @Test func asksWithTheSystemPromptOnceThenOpensSystemSettings() {
        let center = makeCenter()
        center.resolve(.pasting)
        #expect(system.postEventRequests == 1)
        #expect(system.opened.isEmpty)
        #expect(center.watched == [.pasting])
        #expect(center.hasAsked(.pasting))
        center.resolve(.pasting)
        #expect(system.postEventRequests == 1)
        #expect(system.opened == [.accessibility])
        center.request(.pasting)
        #expect(system.postEventRequests == 1)
    }

    @Test func stopsWatchingOnceTheGrantArrives() {
        let center = makeCenter()
        center.request(.selectionImport)
        #expect(system.trustRequests == 1)
        #expect(center.watched == [.selectionImport])
        system.isTrusted = true
        center.refresh()
        #expect(center.watched.isEmpty)
        #expect(center.status(of: .selectionImport) == .granted)
    }

    @Test func grantedCapabilitiesAreNeitherRequestedNorWatched() {
        system.canPostEvents = true
        let center = makeCenter()
        center.resolve(.pasting)
        #expect(system.postEventRequests == 0)
        #expect(center.watched.isEmpty)
    }

    @Test func namesTheAccessibilityPaneForEachMacOSVersion() {
        let pane = SystemSettingsPane.accessibility
        let names = [(26, 4), (27, 0), (27, 2), (27, 3), (28, 0)].map {
            pane.name(on: OperatingSystemVersion(majorVersion: $0.0, minorVersion: $0.1, patchVersion: 0))
        }
        #expect(
            names == [
                "Accessibility", "Device Control and Data Access", "Device Control and Data Access", "System & App Protection Override",
                "System & App Protection Override",
            ])
        system.version = OperatingSystemVersion(majorVersion: 27, minorVersion: 3, patchVersion: 0)
        #expect(makeCenter().accessibilityPaneName == "System & App Protection Override")
        #expect(SystemSettingsPane.accessibility.url?.query == "Privacy_Accessibility")
    }

    @Test func loginItemFailuresExplainThemselves() {
        let center = makeCenter()
        center.setLaunchesAtLogin(true)
        #expect(center.launchesAtLogin)
        #expect(center.loginItemError == nil)
        system.loginItemFailure = Refusal()
        center.setLaunchesAtLogin(false)
        #expect(center.loginItemError == "Operation not permitted")
        system.loginItemFailure = nil
        system.loginItemNeedsApproval = true
        center.setLaunchesAtLogin(true)
        #expect(center.launchesAtLogin)
        #expect(center.loginItemError?.contains("Login Items") == true)
        #expect(PermissionCenter.loginItemStatus(.notFound, location: "").reason?.contains("Applications folder") == true)
    }

    @Test func explainsWhyFeaturesAreUnavailable() {
        system.hasFlowModel = false
        let center = makeCenter()
        #expect(center.availability(of: .wholeSentence).reason == "This copy of Sinea was built without the French language model.")
        settings.language = .english
        #expect(center.availability(of: .wholeSentence).reason == "Whole sentences work in French with the AZERTY layout.")
        #expect(center.availability(of: .recordPhrases).reason == "Phrases to record exist only in French.")
        settings.language = .french
        #expect(center.availability(of: .recordPhrases) == .available)
        settings.learnsFromWriting = false
        #expect(center.availability(of: .recordPhrases).reason?.contains("Keep my traces") == true)
        #expect(center.availability(of: .cleanUp) == .available)
    }

    @Test func attentionGoesToTheMostImportantProblem() {
        system.hasFlowModel = false
        let center = makeCenter()
        #expect(center.attention == .pasting)
        system.canPostEvents = true
        center.refresh()
        #expect(center.attention == .wholeSentenceModel)
        settings.tracesPhrases = false
        #expect(center.attention == nil)
        system.trackpads = nil
        center.refresh()
        #expect(center.attention == .trackpadContacts)
    }
}
