import AppKit
import Observation
import SineaCore

final class AppEnvironment {
    let settings = SettingsStore()
    let history = HistoryStore()
    let activity = ActivityStore()
    let practice = PracticeStore()
    let stats: StatsStore
    let permissions: PermissionCenter
    let data: DataStore
    let traces = Journal(name: "traces", capacity: 200_000_000)
    let sends = Journal(name: "sends")
    private lazy var sent = SentHistory(journal: sends)
    let phrases = Journal(name: "phrases", capacity: nil)
    let flows = Journal(name: "flows", capacity: 200_000_000)
    let overlay: OverlayController
    let personal = PersonalStore()
    let hotKey = HotKey()
    let license = LicenseCenter(configuration: LicenseConfiguration(info: Bundle.main.infoDictionary ?? [:]))
    let gettingStarted = GettingStarted()
    let updates = UpdateCenter(configuration: UpdateConfiguration(info: Bundle.main.infoDictionary ?? [:]))
    private lazy var inbox = InboxCenter(fileURL: data.directory.appending(path: "inbox.json")) { [unowned self] in
        InboxCenter.Signals(
            update: updates.available, milestones: activity.log.milestones, learnedWords: personal.familiarWords.count,
            attention: permissions.attention, license: license.state)
    }
    private let menuBarIcon = MenuBarIcon()
    private let decoders = DecoderStore()
    private let dock = DockPresence()
    private lazy var hub: HubWindow = HubWindow(model: HubModel()) { [unowned self] in
        HubView(
            model: hub.model, settings: settings, activity: activity, practice: practice, personal: personal, permissions: permissions,
            history: history,
            sent: sent, hotKey: hotKey, data: data, license: license, gettingStarted: gettingStarted, updates: updates, inbox: inbox,
            actions: hubActions)
    }
    private lazy var onboarding: OnboardingWindow = OnboardingWindow(model: OnboardingModel()) { [unowned self] in
        OnboardingView(
            model: onboarding.model, settings: settings, hotKey: hotKey, permissions: permissions, trackpad: trackpadCheck,
            sandbox: tracingSandbox, actions: onboardingActions)
    }
    private lazy var trackpadCheck = TrackpadCheck()
    private lazy var tracingSandbox = TracingSandbox(settings: settings, permissions: permissions)

    init() {
        stats = StatsStore(activity: activity)
        permissions = PermissionCenter(settings: settings)
        overlay = OverlayController(
            settings: settings, permissions: permissions, decoders: decoders, personal: personal, history: history, stats: stats,
            traces: traces, sends: sends, phrases: phrases, flows: flows, practice: practice, gettingStarted: gettingStarted)
        data = DataStore(
            personal: personal, traces: traces, flows: flows, sends: sends, phrases: phrases, history: history, stats: stats,
            activity: activity, practice: practice)
        overlay.menuItems = { [unowned self] surface in menuItems(surface: surface) }
        overlay.openHub = { [unowned self] section in openHub(section) }
        overlay.openSettings = { [unowned self] tab in openSettings(tab) }
    }

    func start() {
        Task { await personal.load() }
        Task { await activity.load() }
        Task { await practice.load() }
        dock.start()
        observe({ [settings] in settings.appearance }) { appearance in
            NSApp.appearance = appearance.windowAppearance
        }
        permissions.startObserving()
        overlay.start()
        onboarding.didClose = { [overlay] in overlay.contactObserver = nil }
        onboarding.showIfNeeded()
        observe({ [settings, personal] in personal.familiarWords.union(settings.vocabulary) }) { [decoders] words in
            decoders.loadFlow(vocabulary: words)
        }
        observe({ [settings] in (settings.layout, settings.vocabulary) }) { [decoders] layout, words in
            decoders.load(layout: layout, customWords: words)
        }
        observe({ [settings, overlay] in (settings.shortcut, overlay.isPaused) }) { [hotKey, overlay] shortcut, isPaused in
            hotKey.register(isPaused ? nil : shortcut) { overlay.toggle() }
        }
        if hotKey.registrationFailed, let shortcut = settings.shortcut {
            overlay.post("\(shortcut.title) is taken · click to change", opening: .settings(.general))
        }
        observe({ [settings] in settings.showsPill }) { [overlay] _ in
            overlay.applyPillVisibility()
        }
        observe({ [settings] in settings.opensWithSwipe }) { [overlay] _ in
            overlay.applyTrackpadReading()
        }
        license.start()
        updates.start()
        Task { await inbox.start() }
        observe({ [overlay] in overlay.isOpen }) { [license, overlay] isOpen in
            if !isOpen, let notice = license.dailyNotice() { overlay.post(notice, opening: .settings(.license)) }
        }
        observe({ [settings, stats] in GettingStarted.evidence(settings: settings, stats: stats) }) { [gettingStarted] goals in
            gettingStarted.reach(goals)
        }
    }

    func showWelcome() {
        onboarding.showAgain()
    }

    func openHub(_ section: HubSection? = nil) {
        hub.show(section)
    }

    func openSettings(_ tab: SettingsTab? = nil) {
        hub.showSettings(tab)
    }

    var isHubSidebarCollapsed: Bool {
        hub.model.isSidebarCollapsed
    }

    func toggleHubSidebar() {
        guard NSApp.keyWindow?.identifier == HubWindow.identifier else { return }
        hub.model.toggleSidebar()
    }

    var menuBarImage: NSImage {
        menuBarIcon.image(isPaused: overlay.isPaused, needsAttention: AppMenu(state: menuState, actions: AppMenu.Actions()).status != nil)
    }

    private var menuState: AppMenu.State {
        AppMenu.State(
            isWidgetOpen: overlay.isOpen,
            isPaused: overlay.isPaused,
            shortcut: settings.shortcut,
            recentTexts: history.entries,
            attention: permissions.attention,
            hotKeyFailed: hotKey.registrationFailed,
            today: activity.today
        )
    }

    func menuItems(surface: AppMenu.Surface) -> [MenuItem] {
        menu(surface: surface).items
    }

    private func menu(surface: AppMenu.Surface) -> AppMenu {
        let showSettings: (SettingsTab?) -> Void = { [unowned self] tab in openSettings(tab) }
        let actions = AppMenu.Actions(
            toggleWidget: { [overlay] in overlay.toggle() },
            togglePause: { [overlay] in overlay.isPaused.toggle() },
            fix: { [unowned self] capability in
                switch capability {
                case .trackpadContacts: openHub(.gestures)
                case .wholeSentenceModel: showSettings(.writing)
                default: showSettings(.permissions)
                }
            },
            reinsert: { [overlay] text in overlay.reinsert(text) },
            clearHistory: { [data] in data.erase([.history]) },
            openSettings: showSettings,
            quit: { NSApp.terminate(nil) },
            openHub: { [unowned self] in openHub() },
            practice: { [unowned self] in openHub(.practice) },
            gestures: { [unowned self] in openHub(.gestures) },
            help: { [unowned self] in openHub(.gestures) },
            checkForUpdates: updates.isConfigured ? { [updates] in updates.checkForUpdates() } : nil
        )
        return AppMenu(state: menuState, actions: actions, surface: surface)
    }

    func eraseEverything() {
        data.erase(Set(DataCategory.allCases))
        data.flush()
        try? FileManager.default.removeItem(at: data.directory)
        if let domain = Bundle.main.bundleIdentifier { UserDefaults.standard.removePersistentDomain(forName: domain) }
        NSApp.terminate(nil)
    }

    func flushWrites() {
        data.flush()
    }

    private var hubActions: HubActions {
        let feedback = (Bundle.main.infoDictionary?["SineaFeedbackURL"] as? String).flatMap(URL.init(string:))
        return HubActions(
            openKeyboard: { [overlay] in overlay.open() },
            togglePractice: { [overlay] in overlay.toggleRecordingPhrases() },
            exportRecordings: { [overlay] in overlay.exportRecordings() },
            showWelcome: { [unowned self] in showWelcome() },
            eraseEverything: { [unowned self] in eraseEverything() },
            togglePause: { [overlay] in overlay.isPaused.toggle() },
            isPaused: { [overlay] in overlay.isPaused },
            isPracticing: { [overlay] in overlay.isRecordingPhrases },
            loadPractice: { [phrases] in await PracticeProgress.load(from: phrases, prompts: TypingSession.promptsURL(for: .french)) },
            status: { [unowned self] in menu(surface: .menuBar).status },
            fix: { [unowned self] capability in menu(surface: .menuBar).actions.fix(capability) },
            sendFeedback: feedback.map { url in { NSWorkspace.shared.open(url) } },
            quit: { NSApp.terminate(nil) }
        )
    }

    private var onboardingActions: OnboardingActions {
        OnboardingActions(
            finish: { [unowned self] in onboarding.close() },
            openHub: { [unowned self] section in
                onboarding.close()
                openHub(section)
            },
            readContacts: { [unowned self] reads in
                overlay.contactObserver = reads ? { [trackpadCheck] frame in trackpadCheck.receive(frame) } : nil
            },
            isKeyboardOpen: { [overlay] in overlay.isOpen },
            captureSends: { [unowned self] captures in
                overlay.sendCapture = captures ? { [tracingSandbox] in tracingSandbox.record($0, tally: $1, confirmedAt: $2) } : nil
            }
        )
    }

    private func observe<Value>(_ read: @escaping @MainActor @Sendable () -> Value, apply: @escaping @MainActor @Sendable (Value) -> Void) {
        apply(
            withObservationTracking(read) {
                Task { @MainActor in self.observe(read, apply: apply) }
            })
    }
}
