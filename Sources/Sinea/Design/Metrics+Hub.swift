import CoreGraphics
import SwiftUI

nonisolated extension Metrics {
    enum Hub {
        static let minimumSize = CGSize(width: 780, height: 540)
        static let idealSize = CGSize(width: 900, height: 620)
        static let sidebarWidth: CGFloat = 196
        static let contentMaxWidth: CGFloat = 620
        static let contentInset = EdgeInsets(top: 28, leading: 28, bottom: 32, trailing: 28)
        static let sectionGap: CGFloat = 32
        static let rowHeight: CGFloat = 36
        static let activityCell: CGFloat = 11
        static let activityGap: CGFloat = 3
    }
}
