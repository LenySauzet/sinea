import AppKit
import SineaAssist
import SineaCore
import SwiftUI
import Testing

@testable import Sinea

@Suite(.enabled(if: WidgetStage.output != nil), .serialized)
struct ShellRehearsal {
    @Test(arguments: [false, true]) func hub(dark: Bool) async {
        ShellStage.registerFonts()
        let fresh = ShellFixture()
        let used = ShellFixture()
        used.populateHub()
        for fixture in [fresh, used] { fixture.settings.appearance = dark ? .dark : .light }
        for section in HubSection.allCases {
            for (state, fixture) in [("empty", fresh), ("populated", used)] where section != .gestures || state == "populated" {
                fixture.hub.section = section
                let window = HubWindow(model: fixture.hub, plates: ShellStage.plates) { fixture.hubView }.makeWindow()
                window.setContentSize(Metrics.Hub.idealSize)
                await ShellStage.film(window, "hub-\(section.rawValue)-\(state)", dark: dark)
            }
        }
    }

    @Test(arguments: [false, true]) func listsAdding(dark: Bool) async {
        for (section, populated) in [(HubSection.dictionary, false), (.dictionary, true), (.snippets, false), (.snippets, true)] {
            let fixture = ShellFixture()
            if populated { fixture.populateHub() }
            fixture.settings.appearance = dark ? .dark : .light
            fixture.hub.section = section
            let window = HubWindow(model: fixture.hub, plates: ShellStage.plates) { fixture.hubView }.makeWindow()
            window.setContentSize(Metrics.Hub.idealSize)
            Task {
                try? await Task.sleep(for: .milliseconds(400))
                fixture.hub.startAdding(in: section)
            }
            await ShellStage.film(
                window, "hub-\(section.rawValue)-adding-\(populated ? "populated" : "empty")", dark: dark, settle: .milliseconds(1200))
        }
    }

    @Test(arguments: [false, true]) func hubWide(dark: Bool) async {
        let fixture = ShellFixture()
        fixture.populateHub()
        fixture.settings.appearance = dark ? .dark : .light
        for section in HubSection.allCases {
            fixture.hub.section = section
            let window = HubWindow(model: fixture.hub, plates: ShellStage.plates) { fixture.hubView }.makeWindow()
            window.setFrameAutosaveName("")
            window.setContentSize(NSSize(width: 1_660, height: 1_000))
            await ShellStage.film(window, "hub-\(section.rawValue)-wide", dark: dark)
        }
    }

    @Test(arguments: [false, true]) func home(dark: Bool) async {
        let off = ShellFixture()
        off.populateHub()
        off.settings.learnsFromWriting = false
        let nameless = ShellFixture()
        nameless.hubActions.userName = { "" }
        let wide = ShellFixture()
        wide.populateHub()
        let search = ShellFixture()
        search.populateHub()
        search.hub.historyQuery = "Demain"
        let missing = ShellFixture()
        missing.populateHub()
        missing.hub.historyQuery = "facture"
        for (state, fixture, size) in [
            ("history-off", off, Metrics.Hub.idealSize), ("nameless", nameless, Metrics.Hub.idealSize),
            ("narrow", wide, Metrics.Hub.minimumSize), ("wide", wide, NSSize(width: 1_280, height: 820)),
            ("full", wide, NSSize(width: 1_660, height: 1_000)),
            ("populated", wide, NSSize(width: 1_180, height: 1_560)), ("search", search, NSSize(width: 1_180, height: 1_100)),
            ("no-results", missing, NSSize(width: 1_180, height: 1_000)),
        ] {
            fixture.settings.appearance = dark ? .dark : .light
            fixture.hub.section = .home
            let window = HubWindow(model: fixture.hub, plates: ShellStage.plates) { fixture.hubView }.makeWindow()
            window.setFrameAutosaveName("")
            window.setContentSize(size)
            await ShellStage.film(window, "home-\(state)", dark: dark)
        }
    }

    @Test(arguments: [false, true]) func homeScrolled(dark: Bool) async {
        let fixture = ShellFixture()
        fixture.populateHub()
        fixture.settings.appearance = dark ? .dark : .light
        fixture.hub.section = .home
        for (state, distance) in [("scrolled", 240.0), ("scrolled-end", 100_000.0)] {
            let window = HubWindow(model: fixture.hub, plates: ShellStage.plates) { fixture.hubView }.makeWindow()
            window.setFrameAutosaveName("")
            window.setContentSize(NSSize(width: 1_280, height: 640))
            window.setFrameOrigin(NSPoint(x: -9000, y: -9000))
            window.orderFrontRegardless()
            try? await Task.sleep(for: .milliseconds(900))
            if let scrollView = window.contentView.map(Self.scrollViews)?.max(by: { $0.bounds.height < $1.bounds.height }),
                let document = scrollView.documentView
            {
                let clip = scrollView.contentView
                let top = -clip.contentInsets.top
                let bottom = document.frame.height - clip.bounds.height
                clip.scroll(to: NSPoint(x: 0, y: min(top + distance, bottom)))
                scrollView.reflectScrolledClipView(clip)
            }
            await ShellStage.film(window, "home-\(state)", dark: dark, settle: .milliseconds(600))
        }
    }

    private static func scrollViews(in view: NSView) -> [NSScrollView] {
        (view as? NSScrollView).map { [$0] } ?? view.subviews.flatMap(scrollViews)
    }

    @Test(arguments: [false, true]) func hubSidebar(dark: Bool) async {
        let fixture = ShellFixture()
        fixture.populateHub()
        fixture.settings.appearance = dark ? .dark : .light
        for collapsed in [false, true] {
            fixture.hub.isSidebarCollapsed = collapsed
            for section in [HubSection.insights, .gestures] {
                fixture.hub.section = section
                await filmHub(fixture, "sidebar-\(section.rawValue)-\(collapsed ? "collapsed" : "expanded")", dark: dark)
            }
        }
        fixture.hub.section = .insights
        fixture.hubActions.isPaused = { true }
        await filmHub(fixture, "sidebar-paused", dark: dark)
        fixture.hubActions.isPaused = { false }
        fixture.hub.showSettings(.general)
        await filmHub(fixture, "sidebar-settings-collapsed", dark: dark)
        fixture.hub.showsSettings = false
        for (from, frame) in [(false, 90), (false, 180), (true, 90), (true, 180)] {
            fixture.hub.isSidebarCollapsed = from
            let window = HubWindow(model: fixture.hub, plates: ShellStage.plates) { fixture.hubView }.makeWindow()
            window.setContentSize(Metrics.Hub.idealSize)
            window.appearance = NSAppearance(named: dark ? .darkAqua : .aqua)
            window.setFrameOrigin(NSPoint(x: -9000, y: -9000))
            window.orderFrontRegardless()
            try? await Task.sleep(for: .milliseconds(900))
            fixture.hub.toggleSidebar()
            await ShellStage.film(
                window, "sidebar-\(from ? "expanding" : "collapsing")-\(frame)ms", dark: dark, settle: .milliseconds(frame))
        }
    }

    @Test(arguments: [false, true]) func settingsDismiss(dark: Bool) async {
        let fixture = ShellFixture()
        fixture.populateHub()
        fixture.settings.appearance = dark ? .dark : .light
        for presence in [1.0, 0.75, 0.5, 0.25, 0.05] {
            let scene = ZStack {
                fixture.hubView
                SettingsOverlay(presence: presence, isPresented: false, dismiss: {}) {
                    SettingsView(
                        model: fixture.hub, settings: fixture.settings, history: fixture.history, hotKey: fixture.hotKey,
                        permissions: fixture.permissions, data: fixture.data, license: fixture.license, updates: fixture.updates,
                        showWelcome: {}, exportRecordings: {}, eraseEverything: {}
                    )
                }
            }
            await ShellStage.snapshot(scene, size: Metrics.Hub.idealSize, "settings-dismiss-\(Int(presence * 100))", dark: dark)
        }
    }

    @Test(arguments: [false, true]) func titlebar(dark: Bool) async {
        let keychain = Keychain(service: "app.sinea.keyboard.tests.\(UUID().uuidString)")
        defer { keychain.removeAll() }
        let states = ["Nothing", "Paused", "Trial", "Update", "Permission"].map { name in
            let fixture = ShellFixture()
            fixture.settings.appearance = dark ? .dark : .light
            fixture.inboxSignals.learnedWords = name == "Nothing" ? 0 : 120
            switch name {
            case "Paused": fixture.hubActions.isPaused = { true }
            case "Trial":
                fixture.hubActions.isPaused = { true }
                fixture.license = LicenseCenter(
                    configuration: LicenseConfiguration(organizationID: "org-1", trialDays: 3), keychain: keychain, machine: "Mac")
            case "Update":
                fixture.updates.available = AvailableUpdate(version: "0.2.0", highlights: ["Faster tracing"])
            case "Permission":
                fixture.updates.available = AvailableUpdate(version: "0.2.0")
                fixture.hubActions.status = {
                    AppMenu.Status(message: Capability.pasting.problem, fixTitle: "Fix in Settings…", fix: {})
                }
            default: break
            }
            fixture.inbox.refresh()
            return (name, fixture)
        }
        let board = VStack(alignment: .leading, spacing: 0) {
            ForEach(states, id: \.0) { name, fixture in
                HStack(spacing: 24) {
                    Text(name).textRole(.overline).foregroundStyle(Palette.Ink.tertiary).frame(width: 90, alignment: .leading)
                    Spacer(minLength: 0)
                    HubTitlebarActions(
                        settings: fixture.settings, model: fixture.hub, updates: fixture.updates, inbox: fixture.inbox,
                        license: fixture.license, activity: fixture.activity, data: fixture.data, actions: fixture.hubActions,
                        notify: { _ in })
                }
                .frame(height: Metrics.Hub.trafficLightsMidY * 2)
            }
            HStack(spacing: 24) {
                Text("Hover").textRole(.overline).foregroundStyle(Palette.Ink.tertiary).frame(width: 90, alignment: .leading)
                Spacer(minLength: 0)
                HubTitlebarActions(
                    settings: states[3].1.settings, model: states[3].1.hub, updates: states[3].1.updates, inbox: states[3].1.inbox,
                    license: states[3].1.license, activity: states[3].1.activity, data: states[3].1.data, actions: states[3].1.hubActions,
                    notify: { _ in }
                )
                .environment(\.pinnedInteraction, .hovered)
            }
            .frame(height: Metrics.Hub.trafficLightsMidY * 2 + 40, alignment: .top)
            .padding(.top, 10)
        }
        .padding(.horizontal, 28)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Palette.Surface.base)
        await ShellStage.snapshot(board, size: CGSize(width: 640, height: 400), "titlebar-states", dark: dark)
    }

    @Test(arguments: [false, true]) func titlebarInHub(dark: Bool) async {
        let fixture = ShellFixture()
        fixture.populateHub()
        fixture.settings.appearance = dark ? .dark : .light
        fixture.updates.available = AvailableUpdate(version: "0.2.0")
        fixture.inboxSignals.update = fixture.updates.available
        fixture.inbox.refresh()
        fixture.hub.section = .home
        await filmHub(fixture, "hub-titlebar-update", dark: dark)
    }

    @Test(arguments: [false, true]) func inbox(dark: Bool) async {
        let day = Day(.now)
        let fixture = ShellFixture()
        fixture.inboxSignals = InboxCenter.Signals(
            update: AvailableUpdate(version: "0.2.0", highlights: ["Whole sentences in English", "A calmer keyboard"]),
            milestones: [
                Milestone(day: day, kind: .totalWords(.magazineArticle, total: 5_120)),
                Milestone(day: day.advanced(by: -3), kind: .daysWritten(30)),
            ],
            learnedWords: 260, attention: .pasting)
        fixture.inbox.refresh()
        fixture.inbox.markRead(InboxItem.id(of: .learnedWords(250)))
        let panels = HStack(alignment: .top, spacing: 32) {
            popover("Notifications", InboxPanel(items: fixture.inbox.items, markAllRead: {}) { _ in })
            popover("Notifications", InboxPanel(items: [], markAllRead: {}) { _ in })
        }
        .padding(28)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Palette.Surface.base)
        await ShellStage.snapshot(panels, size: CGSize(width: 940, height: 640), "inbox", dark: dark, settle: .milliseconds(1_500))
    }

    @Test(arguments: [false, true]) func whatsNew(dark: Bool) async throws {
        let resources = URL(filePath: #filePath).deletingLastPathComponent().appending(path: "../../Resources/WhatsNew.md")
        let notes = WhatsNew.parse((try? String(contentsOf: resources, encoding: .utf8)) ?? "").first
        let sheet = WhatsNewView(load: { notes }) {}
            .clipShape(RoundedRectangle(cornerRadius: Radius.stage, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: Radius.stage, style: .continuous).strokeBorder(Palette.Line.separator, lineWidth: 0.5))
            .elevation(.sheet)
            .padding(40)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Palette.Surface.scrim)
            .background(Palette.Surface.base)
        await ShellStage.snapshot(sheet, size: CGSize(width: 600, height: 760), "whats-new", dark: dark, settle: .milliseconds(1_500))
        let fixture = ShellFixture()
        fixture.populateHub()
        fixture.settings.appearance = dark ? .dark : .light
        fixture.hub.section = .home
        fixture.hub.showsWhatsNew = true
        await filmHub(fixture, "hub-whats-new", dark: dark)
    }

    private func popover(_ label: String, _ content: some View) -> some View {
        HubPopover(label: label, dismiss: {}) { content }
    }

    @Test(arguments: [false, true]) func titlebarPopovers(dark: Bool) async {
        let day = Day(.now)
        for (name, popover, hasItems) in [
            ("appearance", TitlebarPopover.appearance, false), ("inbox", .inbox, true), ("inbox-empty", .inbox, false),
            ("menu", .menu, true),
        ] {
            let fixture = ShellFixture()
            fixture.populateHub()
            fixture.settings.appearance = dark ? .dark : .light
            if hasItems {
                fixture.inboxSignals = InboxCenter.Signals(
                    update: AvailableUpdate(version: "0.2.0", highlights: ["Whole sentences in English"]),
                    milestones: [Milestone(day: day, kind: .totalWords(.magazineArticle, total: 5_120))], learnedWords: 260)
                fixture.inbox.refresh()
            }
            fixture.hub.section = .home
            fixture.hub.titlebarPopover = popover
            await filmHub(fixture, "popover-\(name)", dark: dark)
        }
    }

    @Test(arguments: [false, true]) func popoverMenus(dark: Bool) async {
        let fixture = ShellFixture()
        fixture.settings.appearance = .system
        var actions = SineaMenu.Actions()
        actions.sendFeedback = {}
        actions.checkForUpdates = {}
        let sinea = SineaMenu(
            state: SineaMenu.State(firstName: "Léa", totalWords: 12_400, canCheckForUpdates: false),
            actions: actions)
        let nameless = SineaMenu(state: SineaMenu.State(), actions: SineaMenu.Actions())
        let appearance = AppearanceButton(settings: fixture.settings, isPresented: .constant(true))
        let board = HStack(alignment: .top, spacing: 28) {
            popover("Appearance", HubMenu(items: appearance.items, highlighted: "dark") {})
            popover("Sinea Menu", HubMenu(items: sinea.items, highlighted: "whats-new") {})
            popover("Sinea Menu", HubMenu(items: nameless.items) {})
        }
        .padding(28)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Palette.Surface.panel)
        await ShellStage.snapshot(board, size: CGSize(width: 860, height: 420), "popover-menus", dark: dark, settle: .milliseconds(1_000))
    }

    @Test(arguments: [false, true]) func brandOptions(dark: Bool) async {
        let icon = Self.appIcon()
        let options: [(String, AnyView)] = [
            ("A  Mark 22 · SF Semibold 20", AnyView(brand(mark: AnyView(BrandMark()), size: 20, weight: .semibold))),
            ("B  Icon 30 · SF Semibold 19", AnyView(brand(mark: AnyView(appIcon(icon, size: 30)), size: 19, weight: .semibold))),
            ("C  Mark 24 · SF Bold 21", AnyView(brand(mark: AnyView(BrandMark(size: 24)), size: 21, weight: .bold))),
            ("D  Mark 20 · SF Semibold 18", AnyView(brand(mark: AnyView(BrandMark(size: 20)), size: 18, weight: .semibold))),
            (
                "Before  Icon 24 · Serif",
                AnyView(
                    HStack(spacing: 9) {
                        appIcon(icon, size: 24)
                        Text("Sinea").displayRole(.wordmark).foregroundStyle(Palette.Ink.primary)
                    })
            ),
        ]
        let board = HStack(alignment: .top, spacing: 0) {
            ForEach(options, id: \.0) { title, view in
                VStack(alignment: .leading, spacing: 18) {
                    Text(title).textRole(.caption).foregroundStyle(Palette.Ink.tertiary).padding(.leading, 8)
                    view.padding(.leading, 8)
                    VStack(alignment: .leading, spacing: 2) {
                        SidebarRow(title: "Insights", symbol: Symbol.insights, isSelected: true) {}
                        SidebarRow(title: "Practice", symbol: Symbol.practice) {}
                    }
                    .sidebarSelectionPill()
                }
                .frame(width: Metrics.Hub.sidebarRowWidth)
                .padding(.horizontal, Metrics.Hub.sidebarInset)
            }
        }
        .padding(.vertical, 28)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Palette.Surface.base)
        await ShellStage.snapshot(board, size: CGSize(width: 1100, height: 200), "brand-options", dark: dark)
    }

    private func brand(mark: AnyView, size: CGFloat, weight: Font.Weight) -> some View {
        HStack(spacing: 10) {
            mark
            Text("Sinea").font(.system(size: size, weight: weight)).tracking(-0.4).foregroundStyle(Palette.Ink.primary)
        }
    }

    private func appIcon(_ image: NSImage, size: CGFloat) -> some View {
        Image(nsImage: image).resizable().interpolation(.high).frame(width: size, height: size)
    }

    private static func appIcon() -> NSImage {
        let assets = URL(filePath: #filePath).deletingLastPathComponent().appending(path: "../../Support/AppIcon.icon/Assets")
        let layers = ["background", "letter"].compactMap { NSImage(contentsOf: assets.appending(path: "\($0).png")) }
        return NSImage(size: NSSize(width: 256, height: 256), flipped: false) { rect in
            let tile = rect.insetBy(dx: rect.width * 0.1, dy: rect.width * 0.1)
            NSBezierPath(roundedRect: tile, xRadius: tile.width * 0.225, yRadius: tile.width * 0.225).addClip()
            for layer in layers { layer.draw(in: tile) }
            return true
        }
    }

    @Test(arguments: [false, true]) func sidebarHover(dark: Bool) async {
        let scene = HStack(alignment: .top, spacing: 40) {
            VStack(alignment: .leading, spacing: 2) {
                SidebarRow(
                    title: "Insights", symbol: Symbol.insights, keys: ["⌘", "1"], isSelected: true, width: Metrics.Hub.sidebarRowWidth
                ) {}
                SidebarRow(title: "Practice", symbol: Symbol.practice, keys: ["⌘", "2"], width: Metrics.Hub.sidebarRowWidth) {}
                SidebarRow(title: "Dictionary", symbol: Symbol.dictionary, keys: ["⌘", "3"], width: Metrics.Hub.sidebarRowWidth) {}
                    .environment(\.pinnedInteraction, .hovered)
                SidebarRow(title: "Snippets", symbol: Symbol.snippets, keys: ["⌘", "4"], width: Metrics.Hub.sidebarRowWidth) {}
            }
            .sidebarSelectionPill(width: Metrics.Hub.sidebarRowWidth)
            .sidebarHoverPill()
            VStack(alignment: .leading, spacing: 2) {
                SidebarRow(
                    title: "Insights", symbol: Symbol.insights, isSelected: true, isCollapsed: true, width: Metrics.Hub.railRowWidth
                ) {}
                SidebarRow(title: "Practice", symbol: Symbol.practice, isCollapsed: true, width: Metrics.Hub.railRowWidth) {}
                    .environment(\.pinnedInteraction, .hovered)
                SidebarRow(title: "Dictionary", symbol: Symbol.dictionary, isCollapsed: true, width: Metrics.Hub.railRowWidth) {}
            }
            .sidebarSelectionPill(width: Metrics.Hub.railRowWidth)
            .sidebarHoverPill()
        }
        .padding(28)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Palette.Surface.base)
        await ShellStage.snapshot(scene, size: CGSize(width: 480, height: 200), "sidebar-hover", dark: dark)
    }

    @Test(arguments: [false, true]) func gettingStarted(dark: Bool) async {
        let some: Set<GettingStarted.Goal> = [.openWithSwipe, .traceWord, .addWord]
        let scenes: [(name: String, reached: Set<GettingStarted.Goal>, hidden: Bool, collapsed: Bool)] = [
            ("none", [], false, false),
            ("some", some, false, false),
            ("all", Set(GettingStarted.Goal.allCases), false, false),
            ("hidden", some, true, false),
            ("some-collapsed", some, false, true),
            ("all-collapsed", Set(GettingStarted.Goal.allCases), false, true),
        ]
        for scene in scenes {
            let fixture = ShellFixture()
            fixture.populateHub()
            fixture.settings.appearance = dark ? .dark : .light
            fixture.gettingStarted.reach(scene.reached)
            if scene.hidden { fixture.gettingStarted.dismiss() }
            fixture.hub.isSidebarCollapsed = scene.collapsed
            await filmHub(fixture, "sidebar-getting-started-\(scene.name)", dark: dark)
        }
        let card = ShellFixture()
        card.gettingStarted.reach(some)
        let closeup = HStack(alignment: .top, spacing: 28) {
            GettingStartedCard(gettingStarted: card.gettingStarted) { _ in }
            GettingStartedCard(gettingStarted: card.gettingStarted) { _ in }
                .environment(\.pinnedInteraction, .hovered)
        }
        .frame(width: Metrics.Hub.sidebarRowWidth * 2 + 28)
        .padding(28)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Palette.Surface.base)
        await ShellStage.snapshot(closeup, size: CGSize(width: 500, height: 360), "getting-started-card", dark: dark)
        let narrow = ShellFixture()
        narrow.settings.appearance = dark ? .dark : .light
        narrow.gettingStarted.reach(some)
        let window = HubWindow(model: narrow.hub, plates: ShellStage.plates) { narrow.hubView }.makeWindow()
        window.setFrameAutosaveName("")
        window.setContentSize(Metrics.Hub.minimumSize)
        await ShellStage.film(window, "sidebar-getting-started-narrow", dark: dark)
    }

    @Test(arguments: [false, true]) func hubStatusProblem(dark: Bool) async {
        for collapsed in [false, true] {
            let fixture = ShellFixture()
            fixture.populateHub()
            fixture.settings.appearance = dark ? .dark : .light
            fixture.gettingStarted.reach(.traceWord)
            fixture.hubActions.status = { AppMenu.Status(message: Capability.pasting.problem, fixTitle: "Fix in Settings…", fix: {}) }
            fixture.hub.section = .snippets
            fixture.hub.isSidebarCollapsed = collapsed
            await filmHub(fixture, "hub-status-problem-\(collapsed ? "collapsed" : "expanded")", dark: dark)
        }
    }

    @Test func hubPracticeStates() async {
        let english = ShellFixture()
        english.settings.appearance = .light
        english.settings.language = .english
        english.hub.section = .practice
        let englishWindow = HubWindow(model: english.hub, plates: ShellStage.plates) { english.hubView }.makeWindow()
        englishWindow.setContentSize(Metrics.Hub.idealSize)
        await ShellStage.film(englishWindow, "hub-practice-english", dark: false)
        let active = ShellFixture()
        active.populateHub()
        active.hubActions.isPracticing = { true }
        active.hub.section = .practice
        let activeWindow = HubWindow(model: active.hub, plates: ShellStage.plates) { active.hubView }.makeWindow()
        activeWindow.setContentSize(Metrics.Hub.idealSize)
        await ShellStage.film(activeWindow, "hub-practice-active", dark: true)
        let gestures = ShellFixture()
        gestures.settings.appearance = .light
        gestures.settings.opensWithSwipe = false
        gestures.hub.section = .gestures
        let window = HubWindow(model: gestures.hub, plates: ShellStage.plates) { gestures.hubView }.makeWindow()
        window.setFrameAutosaveName("")
        window.setContentSize(Metrics.Hub.minimumSize)
        await ShellStage.film(window, "hub-gestures-narrow", dark: false)
        let size = NSSize(width: Metrics.Hub.idealSize.width - Metrics.Hub.sidebarWidth, height: 2_300)
        let page = NSHostingView(
            rootView: GesturesSection(settings: gestures.settings, selected: .constant(.openAnywhere), showWelcome: {}).frame(
                width: size.width, height: size.height))
        let pageWindow = NSWindow(
            contentRect: NSRect(origin: .zero, size: size), styleMask: [.borderless], backing: .buffered, defer: false)
        pageWindow.contentView = page
        pageWindow.appearance = NSAppearance(named: .darkAqua)
        pageWindow.setFrameOrigin(NSPoint(x: -9000, y: -9000))
        pageWindow.orderFrontRegardless()
        try? await Task.sleep(for: .milliseconds(600))
        let rep = page.bitmapImageRepForCachingDisplay(in: page.bounds)!
        page.cacheDisplay(in: page.bounds, to: rep)
        ShellStage.write(rep, "hub-gestures-page-dark")
        pageWindow.orderOut(nil)
    }

    @Test(arguments: [false, true]) func practicePage(dark: Bool) async {
        for populated in [false, true] {
            let fixture = ShellFixture()
            if populated { fixture.populateHub() }
            fixture.settings.appearance = dark ? .dark : .light
            fixture.hub.section = .practice
            let window = HubWindow(model: fixture.hub, plates: ShellStage.plates) { fixture.hubView }.makeWindow()
            window.setFrameAutosaveName("")
            window.setContentSize(NSSize(width: Metrics.Hub.idealSize.width, height: 1_400))
            await ShellStage.film(window, "practice-\(populated ? "history" : "empty")", dark: dark)
        }
    }

    @Test(arguments: [false, true]) func privacyContribution(dark: Bool) async {
        let fixture = ShellFixture()
        fixture.populateHub()
        await fixture.fillData()
        let pane = PrivacySettings(
            settings: fixture.settings, history: fixture.history, data: fixture.data, notify: { _ in }, exportRecordings: {},
            eraseEverything: {}
        )
        .padding(Metrics.SettingsPanel.contentInset)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(Palette.Surface.panel)
        await ShellStage.snapshot(pane, size: CGSize(width: 720, height: 940), "settings-privacy-contribution", dark: dark)
    }

    @Test(arguments: [false, true]) func settings(dark: Bool) async {
        for tab in SettingsTab.shown(license: false) {
            let fixture = tab == .permissions ? ShellFixture(canPostEvents: true, assistant: .turnedOff) : ShellFixture()
            fixture.populateHub()
            fixture.settings.appearance = dark ? .dark : .light
            if tab == .permissions { fixture.settings.language = .english }
            if tab == .privacy { await fixture.fillData() }
            fixture.hub.section = .insights
            fixture.hub.showSettings(tab)
            await filmHub(fixture, "settings-\(tab.rawValue)", dark: dark)
        }
    }

    @Test(arguments: [false, true]) func license(dark: Bool) async {
        let keychain = Keychain(service: "app.sinea.keyboard.tests.\(UUID().uuidString)")
        let replies = Replies()
        let (api, session) = PolarStub.serve { sent in replies.reply(to: sent) }
        defer {
            keychain.removeAll()
            PolarStub.remove(api)
        }
        var now = Date(timeIntervalSince1970: 1_798_761_600)
        let configuration = LicenseConfiguration(
            organizationID: "org-1", purchaseURL: URL(string: "https://sinea.app/buy"),
            portalURL: URL(string: "https://polar.sh/sinea/portal"), api: api)
        let center = { (trialDays: Int) in
            LicenseCenter(
                configuration: LicenseConfiguration(
                    organizationID: configuration.organizationID, trialDays: trialDays, purchaseURL: configuration.purchaseURL,
                    portalURL: configuration.portalURL, api: api),
                keychain: keychain, session: session, machine: "Léa’s MacBook Pro"
            ) { now }
        }
        let fixture = ShellFixture()
        fixture.settings.appearance = dark ? .dark : .light
        fixture.hub.showSettings(.license)
        fixture.license = center(14)
        now = now.addingTimeInterval(5 * LicenseCenter.day)
        await fixture.license.refresh()
        await filmHub(fixture, "settings-license-trial", dark: dark)
        replies.set(PolarStub.Reply(status: 403, body: PolarFixture.refused), for: "activate")
        await fixture.license.activate("SINEA-0000-0000-0000-00000")
        await filmHub(fixture, "settings-license-error", dark: dark)
        keychain.removeAll()
        fixture.license = center(0)
        await filmHub(fixture, "settings-license-expired", dark: dark)
        replies.set(PolarStub.Reply(status: 200, body: PolarFixture.activated), for: "activate")
        await fixture.license.activate("SINEA-1A2B3C4D-5E6F-7A8B-9C0D-ABCDE")
        await filmHub(fixture, "settings-license-licensed", dark: dark)
        now = now.addingTimeInterval(15 * LicenseCenter.day)
        await fixture.license.refresh()
        await filmHub(fixture, "settings-license-unverified", dark: dark)
        fixture.updates = UpdateCenter(
            configuration: UpdateConfiguration(info: ["SUFeedURL": "https://sinea.app/appcast.xml", "SUPublicEDKey": "key"]))
        for tab in [SettingsTab.privacy, .about] {
            fixture.hub.showSettings(tab)
            await filmHub(fixture, "settings-\(tab.rawValue)-online", dark: dark)
        }
    }

    @Test func settingsProblems() async {
        let fixture = ShellFixture(assistant: .turnedOff, loginFails: true)
        fixture.settings.appearance = .light
        fixture.permissions.setLaunchesAtLogin(true)
        fixture.settings.layout = .qwerty
        fixture.settings.learnsFromWriting = false
        for tab in [SettingsTab.general, .writing] {
            fixture.hub.showSettings(tab)
            await filmHub(fixture, "settings-\(tab.rawValue)-problems", dark: false)
        }
        fixture.hub.showSettings(.general)
        let window = HubWindow(model: fixture.hub, plates: ShellStage.plates) { fixture.hubView }.makeWindow()
        window.setFrameAutosaveName("")
        window.setContentSize(Metrics.Hub.minimumSize)
        await ShellStage.film(window, "settings-general-narrow", dark: true)
    }

    @Test(arguments: [false, true]) func sidebarStates(dark: Bool) async {
        let railProgress = GettingStarted(defaults: MemoryDefaults())
        railProgress.reach([.openWithSwipe, .traceWord])
        let states: [(String, Interaction)] = [("Rest", .rest), ("Hover", .hovered), ("Pressed", .pressed)]
        let board = HStack(alignment: .top, spacing: 28) {
            ForEach(states, id: \.0) { name, state in
                VStack(alignment: .leading, spacing: 10) {
                    Text(name).textRole(.overline).foregroundStyle(Palette.Ink.tertiary).padding(.leading, 10)
                    VStack(alignment: .leading, spacing: 2) {
                        SidebarRow(title: "Dictionary", symbol: Symbol.dictionary) {}
                        SidebarRow(title: "Insights", symbol: Symbol.insights, isSelected: true) {}
                    }
                    .sidebarSelectionPill()
                    .sidebarHoverPill()
                    .environment(\.pinnedInteraction, state)
                }
                .frame(width: 200)
            }
        }
        .padding(28)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Palette.Surface.base)
        await ShellStage.snapshot(board, size: CGSize(width: 740, height: 150), "sidebar-states", dark: dark)
        let rail = HStack(alignment: .top, spacing: 0) {
            VStack(alignment: .leading, spacing: 2) {
                SidebarRow(
                    title: "Insights", symbol: Symbol.insights, keys: ["⌘", "1"], isSelected: true, isCollapsed: true,
                    width: Metrics.Hub.railRowWidth
                ) {}
                SidebarRow(
                    title: "Practice", symbol: Symbol.practice, keys: ["⌘", "2"], isCollapsed: true, width: Metrics.Hub.railRowWidth
                ) {}
                .environment(\.pinnedInteraction, .hovered)
            }
            .sidebarSelectionPill(width: Metrics.Hub.railRowWidth)
            .sidebarHoverPill()
            .frame(width: 200, alignment: .leading)
            VStack(alignment: .leading, spacing: 50) {
                SidebarToggle(isCollapsed: true) {}
                    .environment(\.pinnedInteraction, .hovered)
                GettingStartedRailButton(gettingStarted: railProgress) { _ in }
                    .environment(\.pinnedInteraction, .hovered)
            }
            .padding(.top, 8)
        }
        .padding(28)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Palette.Surface.base)
        await ShellStage.snapshot(rail, size: CGSize(width: 740, height: 190), "sidebar-rail-tooltips", dark: dark)
    }

    private func filmHub(_ fixture: ShellFixture, _ name: String, dark: Bool) async {
        let window = HubWindow(model: fixture.hub, plates: ShellStage.plates) { fixture.hubView }.makeWindow()
        window.setContentSize(Metrics.Hub.idealSize)
        await ShellStage.film(window, name, dark: dark)
    }

    @Test func menuStatus() {
        let item = AppMenu(state: AppMenu.State(attention: .pasting), actions: AppMenu.Actions()).items[0]
        for dark in [false, true] {
            let size = NSSize(width: 260, height: 28)
            let rep = NSBitmapImageRep(
                bitmapDataPlanes: nil, pixelsWide: 520, pixelsHigh: 56, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true,
                isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
            rep.size = size
            NSAppearance(named: dark ? .darkAqua : .aqua)!.performAsCurrentDrawingAppearance {
                NSGraphicsContext.saveGraphicsState()
                NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
                NSColor.windowBackgroundColor.setFill()
                NSRect(origin: .zero, size: size).fill()
                item.image?.draw(in: NSRect(x: 10, y: 6, width: 16, height: 16))
                NSAttributedString(
                    string: item.title,
                    attributes: [.font: NSFont.menuFont(ofSize: 13), .foregroundColor: NSColor.disabledControlTextColor]
                ).draw(at: NSPoint(x: 32, y: 6))
                NSGraphicsContext.restoreGraphicsState()
            }
            ShellStage.write(rep, "menu-status-\(dark ? "dark" : "light")")
        }
    }

    @Test func onboarding() async {
        let fixture = ShellFixture()
        await film(fixture, "1-welcome")
        fixture.onboarding.advance()
        await film(fixture, "2-permissions")
        await film(ShellFixture(canPostEvents: true), "2-permissions-granted", at: .permissions)
        await film(ShellFixture(askedBefore: true), "2-permissions-still-denied", at: .permissions)
        fixture.onboarding.advance()
        await film(fixture, "3-trackpad") {
            for (index, time) in stride(from: 0.0, through: 0.12, by: 0.02).enumerated() {
                let drop = Float(index) * 0.03
                fixture.trackpad.receive(
                    TrackpadFrame(fingers: [Point(0.36, 0.7 - drop), Point(0.5, 0.74 - drop), Point(0.64, 0.69 - drop)], time: time))
            }
        }
        await film(ShellFixture(conflict: .appExpose), "3-trackpad-conflict", at: .trackpad)
        await film(ShellFixture(trackpads: 0), "3-trackpad-none", at: .trackpad)
        let example = ShellFixture()
        example.settings.language = .english
        example.settings.layout = .qwerty
        await film(example, "4-first-sentence-example", at: .firstSentence) { example.sandbox.showExample(at: .press) }
        await film(fixture, "4-first-sentence", at: .firstSentence) {
            fixture.sandbox.showExample(at: .slide)
            fixture.sandbox.record("sounds good to me", tally: SessionTally(startedAt: .now.addingTimeInterval(-4)), confirmedAt: .now)
        }
        fixture.onboarding.advance()
        await film(fixture, "5-summon")
        let unset = ShellFixture()
        unset.settings.shortcut = nil
        await film(unset, "5-summon-no-shortcut", at: .summon)
        fixture.onboarding.advance()
        fixture.onboarding.record(
            FirstSentence(
                traced: "sounds good to me", sent: "Sounds good to me.", isCleaned: true, duration: 4.2, words: 4, rightFirstTime: 4,
                date: .now))
        await film(fixture, "6-done")
        let reduced = ShellFixture()
        reduced.onboarding.advance()
        reduced.onboarding.skipRemaining()
        await film(reduced, "6-done-reduced")
    }

    @Test func onboardingSilk() async {
        for step in OnboardingStep.allCases {
            await ShellStage.snapshot(
                SilkStage(depth: Double(step.rawValue), reducesMotion: false), size: Metrics.Onboarding.size,
                "onboarding-silk-step-\(step.rawValue)",
                dark: true, settle: .milliseconds(200))
        }
        for step in [OnboardingStep.welcome, .firstSentence] {
            await ShellStage.snapshot(
                OnboardingBackdrop(step: step), size: Metrics.Onboarding.size, "onboarding-backdrop-\(step.rawValue)", dark: true,
                settle: .milliseconds(200))
        }
    }

    @Test func onboardingTransitions() async {
        ShellStage.registerFonts()
        let fixture = ShellFixture()
        let window = OnboardingWindow(model: fixture.onboarding) { fixture.onboardingView }.makeWindow()
        window.setFrameOrigin(NSPoint(x: -9000, y: -9000))
        window.orderFrontRegardless()
        try? await Task.sleep(for: .milliseconds(1200))
        for (name, change) in [("forward", fixture.onboarding.advance), ("back", fixture.onboarding.back)] {
            change()
            var elapsed = 0
            for moment in [40, 120, 220, 380] {
                try? await Task.sleep(for: .milliseconds(moment - elapsed))
                elapsed = moment
                capture(window, "onboarding-transition-\(name)-\(moment)ms")
            }
            try? await Task.sleep(for: .milliseconds(900))
        }
        window.orderOut(nil)
    }

    @Test func listRows() async {
        ShellStage.registerFonts()
        let fixture = ShellFixture()
        fixture.populateHub()
        fixture.hub.section = .snippets
        let window = HubWindow(model: fixture.hub, plates: ShellStage.plates) { fixture.hubView }.makeWindow()
        window.setContentSize(Metrics.Hub.idealSize)
        window.setFrameOrigin(NSPoint(x: -9000, y: -9000))
        window.orderFrontRegardless()
        try? await Task.sleep(for: .milliseconds(900))
        let added = Snippet(trigger: "asap", expansion: "As soon as possible")
        let changes: [(String, () -> Void)] = [
            ("insert", { fixture.settings.addSnippet(trigger: added.trigger, expansion: added.expansion) }),
            ("delete", { fixture.settings.removeSnippet(added) }),
        ]
        for (name, change) in changes {
            change()
            var elapsed = 0
            for moment in [40, 110, 200] {
                try? await Task.sleep(for: .milliseconds(moment - elapsed))
                elapsed = moment
                capture(window, "list-row-\(name)-\(moment)ms")
            }
            try? await Task.sleep(for: .milliseconds(600))
        }
        window.orderOut(nil)
    }

    private func capture(_ window: NSWindow, _ name: String) {
        guard let frame = window.contentView?.superview else { return }
        let rep = frame.bitmapImageRepForCachingDisplay(in: frame.bounds)!
        frame.cacheDisplay(in: frame.bounds, to: rep)
        ShellStage.write(rep, name)
    }

    private func film(
        _ fixture: ShellFixture, _ name: String, at step: OnboardingStep? = nil, settle: Duration = .milliseconds(900),
        prepare: () -> Void = {}
    ) async {
        if let step { fixture.onboarding.step = step }
        ShellStage.registerFonts()
        let window = OnboardingWindow(model: fixture.onboarding) { fixture.onboardingView }.makeWindow()
        prepare()
        await ShellStage.film(window, "onboarding-\(name)", dark: true, settle: settle)
    }

    @Test(arguments: [false, true]) func kit(dark: Bool) async {
        await ShellStage.snapshot(KitBoard(), size: KitBoard.size, "kit-components", dark: dark, settle: .milliseconds(1500))
        await ShellStage.snapshot(TypeBoard(), size: TypeBoard.size, "kit-type", dark: dark)
    }

    @Test(arguments: [false, true]) func sentRows(dark: Bool) async {
        let date = Date(timeIntervalSince1970: 1_766_500_000)
        let plain = SentText(
            startedAt: nil, confirmedAt: date, insertedAt: date, original: "Parfait, à tout à l’heure.",
            inserted: "Parfait, à tout à l’heure.", tracedWords: 4, corrections: 0)
        let edited = SentText(
            startedAt: nil, confirmedAt: date, insertedAt: date,
            original: "merci pour le retour je corrige la maquette et je te renvoie le lien ce soir",
            inserted: "Merci pour le retour, je corrige la maquette et je te renvoie le lien ce soir.", tracedWords: 15, corrections: 1)
        let board = VStack(spacing: 56) {
            VStack(spacing: 0) {
                SentRow(text: plain) {}
                SentRow(text: edited) {}
            }
            .padding(4)
            .cardSurface()
            SentRow(text: edited) {}.environment(\.pinnedInteraction, .hovered).padding(4).cardSurface()
            SentRow(text: edited, remove: {}, showsOriginal: true).environment(\.pinnedInteraction, .hovered).padding(4).cardSurface()
        }
        .padding(.horizontal, 24)
        .padding(.top, 24)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(Palette.Surface.panel)
        await ShellStage.snapshot(board, size: CGSize(width: 760, height: 420), "home-rows", dark: dark)
    }

    @Test(arguments: [false, true]) func gestures(dark: Bool) async {
        await ShellStage.snapshot(GestureBoard(), size: GestureBoard.size, "kit-gestures", dark: dark, settle: .milliseconds(1_000))
        let fixture = ShellFixture()
        fixture.populateHub()
        fixture.settings.appearance = dark ? .dark : .light
        fixture.hub.section = .gestures
        for demo in [GestureDemo.openAnywhere, .close, .trace, .send] {
            fixture.hub.gestureDemo = demo
            await filmHub(fixture, "hub-gestures-\(demo.rawValue)", dark: dark)
        }
        fixture.hub.gestureDemo = .trace
        let wide = HubWindow(model: fixture.hub, plates: ShellStage.plates) { fixture.hubView }.makeWindow()
        wide.setFrameAutosaveName("")
        wide.setContentSize(NSSize(width: 1_900, height: Metrics.Hub.idealSize.height))
        await ShellStage.film(wide, "hub-gestures-wide", dark: dark)
    }

    @Test(arguments: [false, true]) func banners(dark: Bool) async throws {
        let photo = try #require(try PlateBundle.make(.home))
        let procedural = try #require(try PlateBundle.empty())
        let board = BannerBoard(photo: photo, procedural: procedural)
        await ShellStage.snapshot(board, size: BannerBoard.size, "kit-banners", dark: dark, settle: .milliseconds(2_500))
    }

    @Test(arguments: [false, true]) func photoBanners(dark: Bool) async throws {
        guard Plate.home.photoURL(in: ShellStage.plates) != nil else { return }
        await ShellStage.snapshot(
            PhotoBannerBoard(), size: PhotoBannerBoard.size, "kit-banners-photo", dark: dark, settle: .milliseconds(2_500))
    }

    @Test func plates() async {
        ShellStage.registerFonts()
        for mood in Mood.allCases {
            for (name, size) in [("banner", CGSize(width: 880, height: 176)), ("onboarding", CGSize(width: 680, height: 580))] {
                let key = ExposureCache.Key(mood: mood, width: Int(size.width), height: Int(size.height), scale: 2, ribbons: 46)
                guard let image = await ExposureCache.shared.image(for: key) else { continue }
                ShellStage.write(NSBitmapImageRep(cgImage: image), "kit-plate-\(name)-\(mood.rawValue)")
            }
        }
        for plate in Plate.allCases {
            for (name, width) in [("wide", 880), ("narrow", 540)] {
                let key = ExposureCache.Key(mood: plate.mood, motif: plate.motif, width: width, height: 176, scale: 2, ribbons: 46)
                guard let image = await ExposureCache.shared.image(for: key) else { continue }
                ShellStage.write(NSBitmapImageRep(cgImage: image), "kit-plate-page-\(plate.rawValue)-\(name)")
            }
        }
    }

    @Test func menuBarIcon() {
        let icon = MenuBarIcon(bundle: MenuBarIconTests.resources)
        let states = [(false, false), (true, false), (false, true), (true, true)]
        for scale in [1, 2] {
            for dark in [false, true] {
                let size = NSSize(width: 8 + CGFloat(states.count) * 30, height: 24)
                let rep = NSBitmapImageRep(
                    bitmapDataPlanes: nil, pixelsWide: Int(size.width) * scale, pixelsHigh: Int(size.height) * scale, bitsPerSample: 8,
                    samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
                rep.size = size
                NSGraphicsContext.saveGraphicsState()
                NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
                (dark ? NSColor(white: 0.13, alpha: 1) : NSColor(white: 0.93, alpha: 1)).setFill()
                NSRect(origin: .zero, size: size).fill()
                for (index, state) in states.enumerated() {
                    let glyph = NSImage(size: Metrics.MenuBarIcon.canvas, flipped: false) { rect in
                        NSAppearance(named: dark ? .darkAqua : .aqua)!.performAsCurrentDrawingAppearance {
                            icon.image(isPaused: state.0, needsAttention: state.1).draw(in: rect)
                        }
                        (dark ? NSColor.white : NSColor.black.withAlphaComponent(0.85)).setFill()
                        rect.fill(using: .sourceAtop)
                        return true
                    }
                    glyph.draw(in: NSRect(x: 8 + CGFloat(index) * 30, y: 3, width: 18, height: 18))
                }
                NSGraphicsContext.restoreGraphicsState()
                ShellStage.write(rep, "menubar-icon-\(scale)x-\(dark ? "dark" : "light")")
            }
        }
    }
}
