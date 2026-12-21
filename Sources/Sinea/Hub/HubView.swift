import SineaCore
import SwiftUI

struct HubView: View {
    @Bindable var model: HubModel
    @Bindable var settings: SettingsStore
    let activity: ActivityStore
    let personal: PersonalStore
    let permissions: PermissionCenter
    let actions: HubActions
    var today: Day?
    @State private var toasts = ToastHost()
    @State private var openedSection: HubSection?
    @State private var hasChangedSection = false
    @Environment(\.openSettings) private var openSettings

    var body: some View {
        HStack(spacing: 0) {
            HubSidebar(
                selection: $model.section, status: actions.status { openSettings() }, shortcut: settings.shortcut,
                openKeyboard: actions.openKeyboard, openSettings: { SettingsTab.open(nil) { openSettings() } },
                openHelp: { model.section = .gestures })
            panel
        }
        .ignoresSafeArea()
        .background(Palette.Surface.base.ignoresSafeArea())
        .frame(minWidth: Metrics.Hub.minimumSize.width, minHeight: Metrics.Hub.minimumSize.height)
        .windowAppearance(settings.appearance)
        .background {
            ForEach(HubSection.allCases) { section in
                Color.clear.hubShortcut(section.keyEquivalent) { model.section = section }
            }
        }
        .onAppear { openedSection = model.section }
        .onChange(of: model.section) { hasChangedSection = true }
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
        .padding([.top, .bottom, .trailing], Metrics.Hub.panelInset)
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
