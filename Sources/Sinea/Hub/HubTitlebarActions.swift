import SineaCore
import SwiftUI

struct HubTitlebarActions: View {
    @Bindable var settings: SettingsStore
    let model: HubModel
    let updates: UpdateCenter
    let inbox: InboxCenter
    let license: LicenseCenter
    let activity: ActivityStore
    let data: DataStore
    let actions: HubActions
    let notify: (String) -> Void

    var body: some View {
        let status = actions.status()
        let isPaused = actions.isPaused()
        let notice = TitlebarNotice.current(
            problem: status?.message, update: updates.available?.version, license: license.reminder, isPaused: isPaused)
        HStack(spacing: Metrics.Hub.titlebarActionGap) {
            TitlebarPill(notice: notice) { if let notice { resolve(notice, status: status) } }
                .padding(.trailing, Metrics.Titlebar.pillGap)
            AppearanceButton(settings: settings)
            InboxButton(inbox: inbox, perform: open)
            SineaMenuButton(firstName: firstName) { menu(isPaused: isPaused).items }
        }
    }

    private var firstName: String? {
        HomeGreeting.firstName(from: actions.userName())
    }

    private func resolve(_ notice: TitlebarNotice, status: AppMenu.Status?) {
        switch notice {
        case .problem: status?.fix()
        case .update: updates.checkForUpdates()
        case .license: model.showSettings(.license)
        case .paused: actions.togglePause()
        }
    }

    private func open(_ item: InboxItem) {
        inbox.markRead(item.id)
        switch item.kind {
        case .update: updates.checkForUpdates()
        case .milestone: model.show(.insights)
        case .learnedWords: model.show(.dictionary)
        case .permission(let capability): actions.fix(capability)
        case .trialEnding, .trialEnded, .licenseUnverified: model.showSettings(.license)
        }
    }

    private func menu(isPaused: Bool) -> SineaMenu {
        SineaMenu(
            state: SineaMenu.State(
                firstName: firstName, totalWords: activity.log.lifetime.words, isPaused: isPaused, shortcut: settings.shortcut,
                canCheckForUpdates: updates.canCheck),
            actions: SineaMenu.Actions(
                whatsNew: { model.showsWhatsNew = true },
                sendFeedback: actions.sendFeedback,
                checkForUpdates: updates.isConfigured ? { updates.checkForUpdates() } : nil,
                exportData: {
                    Task { if await !DataExport.run(data) { notify(DataExport.failure) } }
                },
                togglePause: actions.togglePause,
                openKeyboard: actions.openKeyboard,
                quit: actions.quit))
    }
}
