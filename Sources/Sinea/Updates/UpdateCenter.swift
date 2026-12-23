import AppKit
import Observation
import Sparkle

@Observable
final class UpdateCenter: NSObject, SPUUpdaterDelegate, SPUStandardUserDriverDelegate {
    let configuration: UpdateConfiguration?
    var available: AvailableUpdate?
    private(set) var canCheck = false

    @ObservationIgnored private var controller: SPUStandardUpdaterController?
    @ObservationIgnored private var checking: NSKeyValueObservation?

    init(configuration: UpdateConfiguration?) {
        self.configuration = configuration
    }

    var isConfigured: Bool {
        configuration != nil
    }

    func start() {
        guard isConfigured, controller == nil else { return }
        let controller = SPUStandardUpdaterController(startingUpdater: true, updaterDelegate: self, userDriverDelegate: self)
        self.controller = controller
        checking = controller.updater.observe(\.canCheckForUpdates, options: [.initial, .new]) { [weak self] updater, _ in
            MainActor.assumeIsolated { self?.canCheck = updater.canCheckForUpdates }
        }
    }

    func checkForUpdates() {
        controller?.checkForUpdates(nil)
    }

    func updater(_ updater: SPUUpdater, didFindValidUpdate item: SUAppcastItem) {
        available = Self.update(from: item)
    }

    func updaterDidNotFindUpdate(_ updater: SPUUpdater) {
        available = nil
    }

    func updater(
        _ updater: SPUUpdater, userDidMake choice: SPUUserUpdateChoice, forUpdate updateItem: SUAppcastItem, state: SPUUserUpdateState
    ) {
        if choice == .skip { available = nil }
    }

    var supportsGentleScheduledUpdateReminders: Bool {
        true
    }

    func standardUserDriverShouldHandleShowingScheduledUpdate(_ update: SUAppcastItem, andInImmediateFocus immediateFocus: Bool) -> Bool {
        false
    }

    func standardUserDriverWillHandleShowingUpdate(_ handleShowingUpdate: Bool, forUpdate update: SUAppcastItem, state: SPUUserUpdateState)
    {
        available = Self.update(from: update)
    }

    private static func update(from item: SUAppcastItem) -> AvailableUpdate {
        AvailableUpdate(version: item.displayVersionString, notes: item.itemDescription, format: item.itemDescriptionFormat)
    }
}
