import AppKit
import SineaCore
import SwiftUI

final class OverlayController: NSObject {
    private static let draftKey = "draft"
    private static let departureDuration = Duration.milliseconds(650)

    private let settings: SettingsStore
    private let permissions: PermissionCenter
    private let personal: PersonalStore
    private let stats: StatsStore
    private let phrases: Journal
    private let gettingStarted: GettingStarted
    private let overlay = OverlayModel()
    private let typing: TypingState
    private let session: TypingSession
    private let delivery: TextDelivery
    private let haptics: Haptics
    private let trackpad = TrackpadSurface()
    private let capture: KeyCaptureView
    private let panel: OverlayPanel
    private let pointerLock = PointerLock()
    private let gestureTail = GestureTail()

    private var screen: NSScreen?
    private let dock = DockReveal()
    private var pointerMonitors: [Any] = []
    private var swipe = SwipeTracker()
    private var openingSwipe = MultitouchSwipeRecognizer()
    private var taps = MultitouchTapRecognizer()
    private var hold = RestingHoldRecognizer()
    private var wordHold = RestingHoldRecognizer(fingerCount: 3, holdDuration: 0.34, tolerance: 0.02)
    private var swallowsSecondaryDrag = false
    private var ignoresTouchesUntilLift = false
    private var gestureBelongsToSystem = false
    private var previousFingerCount = 0
    private var pointerBeforeOpening: NSPoint?
    private var draftBeforeSelection: Draft?
    private var actionsAfterFlow: [() -> Void] = []

    var menuItems: (AppMenu.Surface) -> [MenuItem] = { _ in [] }
    var openHub: (HubSection) -> Void = { _ in }
    var openSettings: (SettingsTab) -> Void = { _ in }

    var contactObserver: ((TrackpadFrame) -> Void)? {
        didSet { applyTrackpadReading() }
    }
    var sendCapture: ((String, SessionTally, Date) -> Void)?

    init(
        settings: SettingsStore, permissions: PermissionCenter, decoders: DecoderStore, personal: PersonalStore, history: HistoryStore,
        stats: StatsStore, traces: Journal, sends: Journal, phrases: Journal, flows: Journal, gettingStarted: GettingStarted
    ) {
        self.settings = settings
        self.permissions = permissions
        self.personal = personal
        self.stats = stats
        self.phrases = phrases
        self.gettingStarted = gettingStarted
        typing = TypingState(layout: .make(settings.layout))
        typing.draft = Draft(text: UserDefaults.standard.string(forKey: Self.draftKey) ?? "")
        session = TypingSession(
            state: typing, decoders: decoders, personal: personal, settings: settings, stats: stats, traces: traces, phrases: phrases,
            flows: flows, gettingStarted: gettingStarted)
        haptics = Haptics { [settings] in settings.playsHaptics }

        let hosting = NSHostingView(rootView: AnyView(EmptyView()))
        hosting.sizingOptions = []
        capture = KeyCaptureView(content: hosting)
        panel = OverlayPanel(contentView: capture)
        delivery = TextDelivery(
            overlay: overlay, panel: panel, settings: settings, permissions: permissions, history: history, sends: sends)
        super.init()

        hosting.rootView = AnyView(
            OverlayView(
                overlay: overlay,
                typing: typing,
                settings: settings,
                actions: OverlayActions(
                    toggle: { [weak self] in self?.toggle() },
                    pointer: { [weak self] input in self?.session.handle(input) },
                    selectSuggestion: { [weak self] index in self?.selectSuggestion(index) },
                    select: { [weak self] range in self?.session.select(range) },
                    placeCaret: { [weak self] offset in self?.session.placeGlidingCaret(at: offset) },
                    exportRecordings: { [weak self] in self?.exportRecordings() },
                    menu: { [weak self] surface in self?.menuItems(surface) ?? [] },
                    followNotice: { [weak self] destination, dismissNotice in
                        dismissNotice()
                        self?.follow(destination)
                    }
                )
            ))
        capture.handler = self
        panel.delegate = self
        trackpad.onFrame = { [weak self] frame in self?.receive(frame) }
        dock.onChange = { [weak self] lift in
            var still = Transaction()
            still.disablesAnimations = true
            withTransaction(still) { self?.overlay.dockLift = lift }
            self?.pointerDidMove()
        }
        NotificationCenter.default.addObserver(
            self, selector: #selector(screensDidChange), name: NSApplication.didChangeScreenParametersNotification, object: nil)
        pointerMonitors = [
            NSEvent.addGlobalMonitorForEvents(matching: [.mouseMoved, .leftMouseDragged]) { [weak self] _ in
                MainActor.assumeIsolated { self?.pointerDidMove() }
            },
            NSEvent.addLocalMonitorForEvents(matching: [.mouseMoved, .leftMouseDragged]) { [weak self] event in
                MainActor.assumeIsolated { self?.pointerDidMove() }
                return event
            },
            NSEvent.addLocalMonitorForEvents(matching: [.rightMouseDown, .rightMouseDragged, .rightMouseUp, .scrollWheel, .smartMagnify]) {
                [weak self] event in
                MainActor.assumeIsolated { self?.intercept(event) ?? false } ? nil : event
            },
        ].compactMap { $0 }
    }

    var isOpen: Bool {
        overlay.isOpen
    }

    var isPaused: Bool {
        get { overlay.isPaused }
        set {
            guard overlay.isPaused != newValue else { return }
            overlay.isPaused = newValue
            if newValue { close() }
            applyTrackpadReading()
        }
    }

    var isRecordingPhrases: Bool {
        typing.phrasePrompt != nil
    }

    func start() {
        place()
        applyPillVisibility()
    }

    func applyTrackpadReading() {
        if overlay.isOpen || opensWithSwipe || contactObserver != nil {
            trackpad.start()
        } else {
            trackpad.stop()
        }
    }

    func applyPillVisibility() {
        guard !overlay.isOpen else { return }
        if settings.showsPill {
            panel.orderFrontRegardless()
            pointerDidMove()
        } else {
            panel.orderOut(nil)
        }
    }

    func toggle() {
        overlay.isOpen ? close() : open()
    }

    func open(centeringPointer: Bool = false) {
        guard !overlay.isOpen, !overlay.isRevising else { return }
        importSelection()
        delivery.prepare()
        if typing.layout.id != settings.layout { typing.layout = .make(settings.layout) }
        screen = NSScreen.screens.first { $0.frame.contains(NSEvent.mouseLocation) } ?? NSScreen.main
        overlay.isPillHovered = false

        place()
        panel.ignoresMouseEvents = false
        panel.takeKey()
        withAnimation(Motion.morph) { overlay.isOpen = true }

        taps = MultitouchTapRecognizer()
        hold = RestingHoldRecognizer()
        wordHold = RestingHoldRecognizer(fingerCount: 3, holdDuration: 0.34, tolerance: 0.02)
        applyTrackpadReading()
        session.refresh()
        if centeringPointer {
            pointerBeforeOpening = NSEvent.mouseLocation
            glidePointer(to: geometry.keyboardHome(lift: overlay.dockLift))
        }
        pointerDidMove()
    }

    func close(restoringPointer: Bool = true) {
        guard overlay.isOpen else { return }
        if deferUntilFlowLands({ [weak self] in self?.close(restoringPointer: restoringPointer) }) { return }
        pointerLock.unlock()
        let returnsPointer = restoringPointer && panelFrame.contains(NSEvent.mouseLocation)
        session.reset()
        stats.abandonSession()
        if let draftBeforeSelection { typing.draft = draftBeforeSelection }
        draftBeforeSelection = nil
        typing.replacesSelection = false
        UserDefaults.standard.set(typing.draft.text, forKey: Self.draftKey)

        withAnimation(Motion.collapse) {
            overlay.isOpen = false
        } completion: { [weak self] in
            guard let self, !overlay.isOpen else { return }
            applyPillVisibility()
            pointerDidMove()
        }
        panel.relinquishKey()

        if returnsPointer, let pointerBeforeOpening { glidePointer(to: pointerBeforeOpening) }
        pointerBeforeOpening = nil
        pointerDidMove()
        applyTrackpadReading()
    }

    func toggleRecordingPhrases() {
        if session.isRecordingPhrases {
            session.stopRecordingPhrases()
        } else if let reason = permissions.availability(of: .recordPhrases).reason {
            overlay.post(reason, opening: settings.learnsFromWriting ? .hub(.practice) : .settings(.privacy))
        } else {
            Task {
                await session.startRecordingPhrases()
                if session.isRecordingPhrases, !overlay.isOpen { open() }
            }
        }
    }

    func exportRecordings() {
        let savePanel = NSSavePanel()
        savePanel.nameFieldStringValue = "Sinea Practice.jsonl"
        savePanel.message = "Only the sentences traced in Practice are exported. Nothing else leaves this Mac."
        NSApp.activate()
        guard savePanel.runModal() == .OK, let destination = savePanel.url else { return }
        Task {
            await phrases.copy(to: destination)
            let count = PhraseRecord.all(in: await phrases.text()).count
            overlay.post("Exported \(DisplayFormat.counted(count, "sentence", "sentences"))", opening: .finder(destination))
            if typing.phrasePrompt?.isFinished == true {
                session.stopRecordingPhrases()
                haptics.play(.structure)
            }
        }
    }

    func post(_ text: String, opening destination: PillNotice.Destination? = nil) {
        overlay.post(text, opening: destination)
    }

    func reinsert(_ text: String) {
        close()
        Task { await delivery.insert(text) }
    }

    private func follow(_ destination: PillNotice.Destination) {
        switch destination {
        case .settings(let tab): openSettings(tab)
        case .hub(let section): openHub(section)
        case .finder(let url): NSWorkspace.shared.activateFileViewerSelecting([url])
        }
    }

    private func importSelection() {
        guard let selection = SelectionReader.selectedText() else { return }
        draftBeforeSelection = typing.draft
        typing.draft.replaceAll(with: selection)
        typing.replacesSelection = true
    }

    private func dismiss() {
        if !session.cancelGesture() { close() }
    }

    private func selectSuggestion(_ index: Int) {
        session.selectSuggestion(index)
        panel.makeFirstResponder(capture)
    }

    private func deferUntilFlowLands(_ action: @escaping () -> Void) -> Bool {
        guard let landing = session.landingFlow else { return false }
        if actionsAfterFlow.isEmpty {
            Task { [weak self] in
                await landing.value
                guard let self else { return }
                let actions = actionsAfterFlow
                actionsAfterFlow = []
                actions.forEach { $0() }
            }
        }
        actionsAfterFlow.append(action)
        return true
    }

    private func confirm(revising: Bool = true) {
        if deferUntilFlowLands({ [weak self] in
            guard let self, overlay.isOpen else { return }
            confirm(revising: revising)
        }) {
            return
        }
        if let step = session.commitRecordedPhrase() {
            if step == .finished { exportRecordings() }
            return
        }
        session.completeWord()
        let text = typing.draft.text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return close() }
        session.confirmFlows(in: text)
        let tally = stats.finishSession(words: Tokenizer.words(in: text).count)
        let confirmedAt = Date.now
        var silent = Transaction()
        silent.disablesAnimations = true
        withTransaction(silent) {
            depart(text)
            typing.draft = Draft()
            typing.replacesSelection = false
            session.reset()
            session.refresh()
        }
        draftBeforeSelection = nil
        if let sendCapture { return sendCapture(text, tally, confirmedAt) }
        if settings.learnsFromWriting, settings.learnsWords { personal.learn(from: text) }
        delivery.send(text, allowsRevision: revising, tally: tally, confirmedAt: confirmedAt)
    }

    private func depart(_ text: String) {
        let departure = Departure(text: text)
        overlay.departure = departure
        Task { [weak self] in
            try? await Task.sleep(for: Self.departureDuration)
            if self?.overlay.departure == departure { self?.overlay.departure = nil }
        }
    }

    private var opensWithSwipe: Bool {
        settings.opensWithSwipe && !overlay.isPaused
    }

    private func receive(_ frame: TrackpadFrame) {
        contactObserver?(frame)
        if opensWithSwipe, previousFingerCount < openingSwipe.fingerCount, frame.fingers.count >= openingSwipe.fingerCount {
            gestureBelongsToSystem = !overlay.isOpen && SystemOverview.isShowing
        }
        previousFingerCount = frame.fingers.count
        if opensWithSwipe, openingSwipe.track(fingers: frame.fingers, at: frame.time) {
            ignoresTouchesUntilLift = true
            if !gestureBelongsToSystem {
                haptics.play(.structure)
                if overlay.isOpen {
                    dismiss()
                } else {
                    open(centeringPointer: true)
                    gettingStarted.reach(.openWithSwipe)
                }
            }
        }
        if ignoresTouchesUntilLift {
            if frame.fingers.isEmpty { ignoresTouchesUntilLift = false }
            return
        }
        guard overlay.isOpen else { return }
        if let fingers = taps.track(fingers: frame.fingers, at: frame.time) {
            session.handleTap(fingers: fingers)
        }
        if let event = hold.track(fingers: frame.fingers, at: frame.time) {
            session.glideCaret(event)
            session.isGliding ? pointerLock.lock() : pointerLock.unlock()
        }
        if let event = wordHold.track(fingers: frame.fingers, at: frame.time) {
            session.holdThreeFingers(event)
        }
        session.handleTrackpadContact(fingerCount: frame.fingers.count)
    }

    private func intercept(_ event: NSEvent) -> Bool {
        guard overlay.isOpen else { return interceptOverPill(event) }
        if event.type == .rightMouseUp, session.isGliding { session.releaseGlideSelection() }
        if swallowsSecondaryDrag, event.type == .rightMouseDragged || event.type == .rightMouseUp {
            if event.type == .rightMouseUp { swallowsSecondaryDrag = false }
            return true
        }
        guard panelFrame.contains(NSEvent.mouseLocation) else { return false }
        switch event.type {
        case .rightMouseDown:
            swallowsSecondaryDrag = true
            if !trackpad.isReading {
                session.handle(.secondaryClick)
            } else if previousFingerCount >= 2 {
                session.clickWithTwoFingers()
            }
            return true
        case .rightMouseDragged, .rightMouseUp, .smartMagnify:
            return true
        case .scrollWheel where event.hasPreciseScrollingDeltas:
            handleSwipe(event)
            return true
        default:
            return false
        }
    }

    private func interceptOverPill(_ event: NSEvent) -> Bool {
        guard !overlay.isPaused, event.type == .scrollWheel, event.hasPreciseScrollingDeltas, settings.showsPill,
            pillFrame.contains(NSEvent.mouseLocation)
        else { return false }
        handleSwipe(event)
        return true
    }

    private func handleSwipe(_ event: NSEvent) {
        guard event.momentumPhase.isEmpty, !session.isTracing, !session.isGliding else { return }
        if event.phase == .began { swipe.begin() }
        guard event.phase == .began || event.phase == .changed else { return }
        let inverted = event.isDirectionInvertedFromDevice
        let upward = inverted ? -event.scrollingDeltaY : event.scrollingDeltaY
        let rightward = inverted ? event.scrollingDeltaX : -event.scrollingDeltaX
        switch swipe.track(rightward: Double(rightward), upward: Double(upward)) {
        case .up where overlay.isOpen: confirm()
        case .up:
            haptics.play(.structure)
            open()
        case .down where overlay.isOpen && session.isRecordingPhrases: session.returnToPreviousPhrase()
        case .down where overlay.isOpen:
            gestureTail.swallowRemainder()
            dismiss()
        case .left where overlay.isOpen: session.swipeLeft()
        case .right where overlay.isOpen: session.swipeRight()
        default: break
        }
    }

    private var geometry: PanelGeometry {
        PanelGeometry(windowFrame: panel.frame, layout: typing.layout)
    }

    private var pillFrame: NSRect {
        geometry.pillFrame(isHovered: overlay.isPillHovered, lift: overlay.dockLift)
    }

    private var panelFrame: NSRect {
        geometry.panelFrame(draftHeight: overlay.draftHeight, lift: overlay.dockLift)
    }

    private func place() {
        guard let visibleFrame = (screen ?? NSScreen.main)?.visibleFrame else { return }
        let frame = PanelGeometry.windowFrame(for: typing.layout, in: visibleFrame)
        if panel.frame != frame { panel.setFrame(frame, display: false) }
        overlay.draftMaximumHeight = Metrics.draftMaximumHeight(typing.layout, windowHeight: frame.height)
    }

    private func glidePointer(to target: NSPoint) {
        Task { [weak self] in
            await PointerGlide.glide(to: target)
            self?.pointerDidMove()
        }
    }

    private func pointerDidMove() {
        let location = NSEvent.mouseLocation
        dock.pointerMoved(to: location, on: screen ?? NSScreen.main)
        let isOverPill = pillFrame.contains(location)
        let isHovering = !overlay.isOpen && isOverPill
        if overlay.isPillHovered != isHovering { overlay.isPillHovered = isHovering }
        guard NSEvent.pressedMouseButtons == 0 else { return }
        let isInteractive = isOverPill || (overlay.isOpen && panelFrame.contains(location))
        if panel.ignoresMouseEvents == isInteractive { panel.ignoresMouseEvents = !isInteractive }
    }

    @objc private func screensDidChange() {
        if !NSScreen.screens.contains(where: { $0 == screen }) { screen = nil }
        place()
    }
}

extension OverlayController: NSWindowDelegate {
    func windowDidResignKey(_ notification: Notification) {
        guard !panel.isLendingKey else { return }
        close(restoringPointer: false)
    }
}

extension OverlayController: KeyCaptureHandler {
    func handle(_ command: KeyCommand) {
        switch command {
        case .space: session.insertSpace()
        case .confirm: confirm()
        case .confirmOriginal: confirm(revising: false)
        case .newline: session.insertNewline()
        case .dismiss: dismiss()
        case .cycleSuggestion(let backward): session.cycleAlternatives(backward: backward)
        case .edit(let action): session.perform(action)
        case .undo: session.undo()
        case .redo: session.redo()
        case .copy:
            NSPasteboard.general.replaceContents(with: typing.draft.selection.isEmpty ? typing.draft.text : typing.draft.selectedText)
        case .cut: session.cutSelection().map(NSPasteboard.general.replaceContents)
        case .paste: NSPasteboard.general.string(forType: .string).map(session.insertTyped)
        }
    }

    func insert(_ text: String) {
        session.insertTyped(text)
    }

    func compose(_ text: String?) {
        session.setComposing(text)
    }
}
