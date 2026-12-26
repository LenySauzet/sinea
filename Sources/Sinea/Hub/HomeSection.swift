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
    @FocusState private var isSearchFocused: Bool

    private var currentDay: Day {
        today ?? activity.day(of: .now)
    }

    private var isWide: Bool {
        width - Metrics.Hub.pagePadding.leading - Metrics.Hub.pagePadding.trailing >= Metrics.Home.twoColumnWidth
    }

    var body: some View {
        Group {
            if isWide { columns } else { stacked }
        }
        .onGeometryChange(for: CGFloat.self) {
            $0.size.width
        } action: {
            width = $0
        }
        .hubShortcut("f") { isSearchFocused = true }
        .task { await sent.load() }
    }

    private var greeting: some View {
        PageHeader(HomeGreeting.title(fullName: fullName, isReturning: activity.log.lifetime.words > 0))
            .pageEntrance(0)
    }

    private var stacked: some View {
        HubPage(width: .fill) {
            greeting
            banner.pageEntrance(1)
            insights(isStacked: false).pageEntrance(2)
            history.pageEntrance(3)
        }
    }

    private var columns: some View {
        let padding = Metrics.Hub.pagePadding
        return VStack(alignment: .leading, spacing: Metrics.Hub.blockGap) {
            greeting
                .padding(.top, padding.top)
                .padding(.horizontal, padding.leading)
            ZStack(alignment: .topTrailing) {
                ScrollView {
                    VStack(alignment: .leading, spacing: Metrics.Hub.blockGap) {
                        banner.pageEntrance(1)
                        history.pageEntrance(3)
                    }
                    .padding(.leading, padding.leading)
                    .padding(.trailing, padding.trailing + Metrics.Home.asideWidth + Metrics.Hub.blockGap)
                    .padding(.bottom, padding.bottom)
                    .rigidScrollEdges()
                }
                .scrollIndicators(.never)
                .scrollEdgeFade()
                insights(isStacked: true)
                    .frame(width: Metrics.Home.asideWidth)
                    .padding(.trailing, padding.trailing)
                    .pageEntrance(2)
            }
        }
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
