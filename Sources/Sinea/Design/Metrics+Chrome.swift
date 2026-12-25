import CoreGraphics

nonisolated extension Metrics {
    enum ReleaseNotes {
        static let width: CGFloat = 480
        static let plateHeight: CGFloat = 150
        static let listHeight: CGFloat = 380
    }

    enum Inbox {
        static let width: CGFloat = 372
        static let listHeight: CGFloat = 460
        static let plateHeight: CGFloat = 150
        static let icon: CGFloat = 28
        static let unreadDot: CGFloat = 6
    }

    enum Popover {
        static let gap: CGFloat = 4
        static let margin: CGFloat = 8
        static let inset: CGFloat = 5
        static let menuWidth: CGFloat = 236
        static let rowHeight: CGFloat = 28
        static let symbolWidth: CGFloat = 18
        static let monogram: CGFloat = 32
    }

    enum Titlebar {
        static let avatar: CGFloat = 22
        static let pillGap: CGFloat = 6
        static let badge: CGFloat = 7
    }
}
