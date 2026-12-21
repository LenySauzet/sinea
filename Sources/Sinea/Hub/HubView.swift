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

    var body: some View {
        NavigationSplitView {
            List(HubSection.allCases, selection: selection) { section in
                Label(section.title, systemImage: section.symbol)
            }
            .navigationSplitViewColumnWidth(Metrics.Hub.sidebarWidth)
        } detail: {
            detail
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Palette.Surface.canvas)
        }
        .frame(minWidth: Metrics.Hub.minimumSize.width, minHeight: Metrics.Hub.minimumSize.height)
        .windowAppearance(settings.appearance)
        .background {
            ForEach(HubSection.allCases) { section in
                Color.clear.hubShortcut(section.keyEquivalent) { model.section = section }
            }
        }
    }

    private var selection: Binding<HubSection?> {
        Binding(get: { model.section }, set: { if let section = $0 { model.section = section } })
    }

    @ViewBuilder
    private var detail: some View {
        switch model.section {
        case .progress:
            ProgressSection(
                model: model, activity: activity, openKeyboard: actions.openKeyboard, seeGestures: { model.section = .gestures },
                today: today)
        case .practice:
            PracticeSection(model: model, settings: settings, permissions: permissions, actions: actions)
        case .dictionary:
            DictionarySection(settings: settings, personal: personal)
        case .textShortcuts:
            TextShortcutsSection(settings: settings)
        case .gestures:
            GesturesSection(settings: settings, showWelcome: actions.showWelcome)
        }
    }
}
