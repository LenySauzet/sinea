import SineaCore
import SwiftUI

struct HomeSection: View {
    @Bindable var model: HubModel
    let settings: SettingsStore
    let activity: ActivityStore
    let sent: SentHistory
    let fullName: String
    let openKeyboard: () -> Void
    var today: Day?
    @State private var width: CGFloat = 0
    @State private var feedHeight: CGFloat = 0
    @FocusState private var isSearchFocused: Bool

    private var currentDay: Day {
        today ?? activity.day(of: .now)
    }

    private var isWide: Bool {
        width - Metrics.Hub.pagePadding.leading - Metrics.Hub.pagePadding.trailing >= Metrics.Home.twoColumnWidth
    }

    var body: some View {
        HubPage(width: .fill) {
            PageHeader(HomeGreeting.title(fullName: fullName, isReturning: activity.log.lifetime.words > 0))
                .pageEntrance(0)
            if isWide {
                HStack(alignment: .top, spacing: Metrics.Hub.blockGap) {
                    VStack(alignment: .leading, spacing: Metrics.Hub.blockGap) {
                        banner.pageEntrance(1)
                        history.pageEntrance(3)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .onGeometryChange(for: CGFloat.self) {
                        $0.size.height
                    } action: {
                        feedHeight = $0
                    }
                    insights(isStacked: true)
                        .frame(width: Metrics.Home.asideWidth)
                        .pinnedWhileScrolling(below: Metrics.Hub.pagePadding.top, within: feedHeight)
                        .pageEntrance(2)
                }
            } else {
                banner.pageEntrance(1)
                insights(isStacked: false).pageEntrance(2)
                history.pageEntrance(3)
            }
        }
        .onGeometryChange(for: CGFloat.self) {
            $0.size.width
        } action: {
            width = $0
        }
        .hubShortcut("f") { isSearchFocused = true }
        .task { await sent.load() }
    }

    private var banner: some View {
        let discovery = Discovery.of(currentDay)
        return Banner(
            plate: .home, headline: discovery.headline, message: discovery.message,
            action: Banner.Action(title: discovery.actionTitle) { model.show(discovery.destination) })
    }

    private func insights(isStacked: Bool) -> some View {
        QuickInsights(log: activity.log, today: currentDay, isStacked: isStacked) { model.show(.insights) }
    }

    private var history: some View {
        SentHistoryList(
            history: sent, isEnabled: settings.learnsFromWriting, today: currentDay, query: $model.historyQuery,
            isSearchFocused: $isSearchFocused, openPrivacy: { model.showSettings(.privacy) }, openKeyboard: openKeyboard)
    }
}
