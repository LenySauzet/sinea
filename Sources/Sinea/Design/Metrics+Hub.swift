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
        static let sidebarToggleLeading: CGFloat = 86
        static let trafficLightsMidY: CGFloat = 26
        static let titlebarButton = CGSize(width: 30, height: 30)
        static let titlebarGlyph: CGFloat = 17
        static let titlebarActionGlyph: CGFloat = 16
        static let titlebarActionGap: CGFloat = 4
        static let sidebarSymbol: CGFloat = 16
        static let sidebarSymbolWidth: CGFloat = 22
        static let sidebarRowPadding: CGFloat = 8
        static let brandMark: CGFloat = 22
        static let panelInset: CGFloat = 8
        static let pagePadding = EdgeInsets(top: 30, leading: 32, bottom: 32, trailing: 32)
        static let pageMaxWidth: CGFloat = 920
        static let blockGap: CGFloat = 20
        static let sidebarRowHeight: CGFloat = 34
        static let titlebarHeight: CGFloat = 46
        static let gestureListWidth: CGFloat = 246
        static let gestureStageHeight: CGFloat = 320
        static let activityCell: CGFloat = 13
        static let activityColumnGap: CGFloat = 4
        static let activityRowGap: CGFloat = 3
        static let activityWeeks = [52, 43, 34, 30, 26, 22]
    }
}
