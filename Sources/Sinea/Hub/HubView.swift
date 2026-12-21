import SineaCore
import SwiftUI

struct HubView: View {
    @Bindable var model: HubModel
    @Bindable var settings: SettingsStore
    let activity: ActivityStore
    let personal: PersonalStore
    let permissions: PermissionCenter
    let history: HistoryStore
    let hotKey: HotKey
    let data: DataStore
    let actions: HubActions
    var today: Day?
    @State private var toasts = ToastHost()
    @State private var openedSection: HubSection?
    @State private var hasChangedSection = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            HStack(spacing: 0) {
                HubSidebar(
                    selection: $model.section, isCollapsed: model.isSidebarCollapsed, status: actions.status(),
                    shortcut: settings.shortcut, openKeyboard: actions.openKeyboard, openSettings: { model.showSettings() },
                    openHelp: { model.section = .gestures }
                )
                .zIndex(1)
                panel
            }
            .overlay(alignment: .topLeading) {
                SidebarToggle(isCollapsed: model.isSidebarCollapsed, toggle: model.toggleSidebar)
                    .position(x: Metrics.Hub.sidebarToggleLeading + 13, y: Metrics.Hub.trafficLightsMidY)
            }
            .animation(reduceMotion ? nil : Motion.sidebar, value: model.isSidebarCollapsed)
            .accessibilityHidden(model.showsSettings)
            settingsOverlay
        }
        .animation(Motion.adaptive(Motion.sheetIn, reduceMotion: reduceMotion), value: model.showsSettings)
        .ignoresSafeArea()
        .background(Palette.Surface.base.ignoresSafeArea())
        .frame(minWidth: Metrics.Hub.minimumSize.width, minHeight: Metrics.Hub.minimumSize.height)
        .background {
            ForEach(HubSection.allCases) { section in
                Color.clear.hubShortcut(section.keyEquivalent) { model.show(section) }
            }
        }
        .onAppear { openedSection = model.section }
        .onChange(of: model.section) { hasChangedSection = true }
    }

    private var settingsOverlay: some View {
        GeometryReader { proxy in
            let size = Metrics.SettingsPanel.fitted(in: proxy.size)
            ZStack {
                if model.showsSettings {
                    Palette.Surface.scrim
                        .contentShape(Rectangle())
                        .onTapGesture { model.showsSettings = false }
                        .accessibilityHidden(true)
                        .transition(.opacity)
                    SettingsView(
                        model: model, settings: settings, history: history, hotKey: hotKey, permissions: permissions, data: data,
                        showWelcome: actions.showWelcome, eraseEverything: actions.eraseEverything
                    )
                    .frame(width: size.width, height: size.height)
                    .transition(panelTransition)
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
    }

    private var panelTransition: AnyTransition {
        if reduceMotion { return .opacity }
        return .asymmetric(
            insertion: .scale(scale: 0.97).combined(with: .opacity).animation(Motion.sheetIn),
            removal: .scale(scale: 0.985).combined(with: .opacity).animation(Motion.sheetOut))
    }

    private var animatesEntrance: Bool {
        hasChangedSection || (openedSection.map { $0 != model.section } ?? false)
    }

    private var panel: some View {
        let shape = RoundedRectangle(cornerRadius: Radius.panel, style: .continuous)
        return ZStack(alignment: .topLeading) {
            page(model.section)
                .id(model.section)
                .transition(.asymmetric(insertion: .identity, removal: .opacity))
        }
        .animation(Motion.pageOut, value: model.section)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .environment(\.animatesPageEntrance, animatesEntrance)
        .toastHost(toasts)
        .background(shape.fill(Palette.Surface.panel))
        .clipShape(shape)
        .overlay(shape.strokeBorder(Palette.Line.hairline, lineWidth: 0.5))
        .elevation(.panel)
        .padding([.bottom, .trailing], Metrics.Hub.panelInset)
        .padding(.top, model.isSidebarCollapsed ? Metrics.Hub.railPanelTop : Metrics.Hub.panelInset)
    }

    @ViewBuilder
    private func page(_ section: HubSection) -> some View {
        switch section {
        case .progress:
            ProgressSection(
                model: model, activity: activity, openKeyboard: actions.openKeyboard, seeGestures: { model.section = .gestures },
                today: today)
        case .practice:
            PracticeSection(model: model, settings: settings, permissions: permissions, actions: actions)
        case .dictionary:
            DictionarySection(model: model, settings: settings, personal: personal)
        case .textShortcuts:
            TextShortcutsSection(model: model, settings: settings)
        case .gestures:
            GesturesSection(settings: settings, showWelcome: actions.showWelcome)
        }
    }
}
