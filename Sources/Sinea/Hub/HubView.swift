import SineaCore
import SwiftUI

struct HubView: View {
    @Bindable var model: HubModel
    @Bindable var settings: SettingsStore
    let activity: ActivityStore
    let practice: PracticeStore
    let personal: PersonalStore
    let permissions: PermissionCenter
    let history: HistoryStore
    let sent: SentHistory
    let hotKey: HotKey
    let data: DataStore
    let license: LicenseCenter
    let gettingStarted: GettingStarted
    let updates: UpdateCenter
    let inbox: InboxCenter
    let actions: HubActions
    var today: Day?
    @State private var toasts = ToastHost()
    @State private var isSettingsMounted = false
    @State private var settingsPresence = 0.0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            HStack(spacing: 0) {
                HubSidebar(
                    selection: $model.section, isCollapsed: model.isSidebarCollapsed, gettingStarted: gettingStarted,
                    start: start, openSettings: { model.showSettings() }
                )
                .zIndex(1)
                panel
            }
            .overlay(alignment: .top) { titlebar }
            .hubPopoverHost()
            .animation(reduceMotion ? nil : Motion.sidebar, value: model.isSidebarCollapsed)
            .accessibilityHidden(model.showsSettings || model.showsWhatsNew)
            .pointingHandSuppressed(model.showsSettings || model.showsWhatsNew)
            settingsOverlay
                .disabled(model.showsWhatsNew)
                .accessibilityHidden(model.showsWhatsNew)
            WhatsNewOverlay(isPresented: model.showsWhatsNew) { model.showsWhatsNew = false }
        }
        .ignoresSafeArea()
        .background(Palette.Surface.base.ignoresSafeArea())
        .frame(minWidth: Metrics.Hub.minimumSize.width, minHeight: Metrics.Hub.minimumSize.height)
        .background {
            ForEach(HubSection.allCases) { section in
                Color.clear.hubShortcut(section.keyEquivalent) { model.show(section) }
            }
        }
    }

    private var titlebar: some View {
        HStack(spacing: 0) {
            SidebarToggle(isCollapsed: model.isSidebarCollapsed, toggle: model.toggleSidebar)
            Spacer(minLength: 0)
            HubTitlebarActions(
                settings: settings, model: model, updates: updates, inbox: inbox, license: license, activity: activity, data: data,
                actions: actions, notify: { toasts.show(Toast($0)) })
        }
        .padding(.leading, Metrics.Hub.sidebarToggleLeading)
        .padding(.trailing, Metrics.Hub.panelInset)
        .frame(height: Metrics.Hub.trafficLightsMidY * 2)
    }

    private var settingsOverlay: some View {
        ZStack {
            if isSettingsMounted {
                SettingsOverlay(presence: settingsPresence, isPresented: model.showsSettings, dismiss: { model.showsSettings = false }) {
                    SettingsView(
                        model: model, settings: settings, history: history, hotKey: hotKey, permissions: permissions, data: data,
                        license: license, updates: updates, showWelcome: actions.showWelcome, exportRecordings: actions.exportRecordings,
                        eraseEverything: actions.eraseEverything)
                }
            }
        }
        .onAppear { if model.showsSettings { present() } }
        .onChange(of: model.showsSettings) { model.showsSettings ? present() : dismissSettings() }
    }

    private func start(_ goal: GettingStarted.Goal) {
        switch goal.destination {
        case .keyboard: actions.openKeyboard()
        case .section(let section): model.show(section)
        case .adding(let section): model.startAdding(in: section)
        case .gesture(let demo):
            model.gestureDemo = demo
            model.show(.gestures)
        }
    }

    private func present() {
        isSettingsMounted = true
        withAnimation(Motion.adaptive(Motion.sheetIn, reduceMotion: reduceMotion)) { settingsPresence = 1 }
    }

    private func dismissSettings() {
        withAnimation(Motion.adaptive(Motion.sheetOut, reduceMotion: reduceMotion)) {
            settingsPresence = 0
        } completion: {
            if !model.showsSettings { isSettingsMounted = false }
        }
    }

    private var panel: some View {
        let shape = RoundedRectangle(cornerRadius: Radius.panel, style: .continuous)
        return ZStack(alignment: .topLeading) {
            page(model.section)
                .id(model.section)
                .transition(pageTransition)
        }
        .animation(Motion.pageOut, value: model.section)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .toastHost(toasts)
        .background(shape.fill(Palette.Surface.panel))
        .clipShape(shape)
        .overlay(shape.strokeBorder(Palette.Line.hairline, lineWidth: 0.5))
        .elevation(.panel)
        .padding([.bottom, .trailing], Metrics.Hub.panelInset)
        .padding(.top, Metrics.Hub.titlebarHeight)
    }

    private var pageTransition: AnyTransition {
        let entrance = reduceMotion ? AnyTransition.opacity : .opacity.combined(with: .offset(y: Motion.pageRise))
        return .asymmetric(insertion: entrance.animation(Motion.adaptive(Motion.pageIn, reduceMotion: reduceMotion)), removal: .opacity)
    }

    @ViewBuilder
    private func page(_ section: HubSection) -> some View {
        switch section {
        case .home:
            HomeSection(
                model: model, settings: settings, activity: activity, sent: sent, fullName: actions.userName(),
                openKeyboard: actions.openKeyboard, today: today)
        case .insights:
            InsightsSection(
                model: model, activity: activity, openKeyboard: actions.openKeyboard, seeGestures: { model.section = .gestures },
                today: today)
        case .practice:
            PracticeSection(model: model, settings: settings, permissions: permissions, practice: practice, actions: actions)
        case .dictionary:
            DictionarySection(model: model, settings: settings, personal: personal)
        case .snippets:
            SnippetsSection(model: model, settings: settings)
        case .gestures:
            GesturesSection(settings: settings, selected: $model.gestureDemo, showWelcome: actions.showWelcome)
        }
    }
}
