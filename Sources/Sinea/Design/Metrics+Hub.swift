import CoreGraphics
import SwiftUI

nonisolated extension Metrics {
    enum Hub {
        static let minimumSize = CGSize(width: 860, height: 600)
        static let idealSize = CGSize(width: 980, height: 700)
        static let sidebarWidth: CGFloat = 220
        static let railWidth: CGFloat = 72
        static let sidebarInset: CGFloat = 17
        static let railRowWidth: CGFloat = 38
        static let sidebarRowWidth = sidebarWidth - sidebarInset * 2
        static let sidebarToggleLeading: CGFloat = 88
        static let trafficLightsMidY: CGFloat = 26
        static let railPanelTop: CGFloat = 46
        static let panelInset: CGFloat = 8
        static let pagePadding = EdgeInsets(top: 30, leading: 32, bottom: 32, trailing: 32)
        static let pageMaxWidth: CGFloat = 900
        static let blockGap: CGFloat = 20
        static let sidebarRowHeight: CGFloat = 32
        static let titlebarHeight: CGFloat = 52
        static let gestureListWidth: CGFloat = 246
        static let gestureStageHeight: CGFloat = 284
        static let activityCell: CGFloat = 13
        static let activityColumnGap: CGFloat = 4
        static let activityRowGap: CGFloat = 3
        static let activityWeeks = [34, 30, 26, 22]
    }
}
