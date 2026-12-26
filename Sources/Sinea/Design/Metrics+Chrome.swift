import CoreGraphics

nonisolated extension Metrics {
    enum ReleaseNotes {
        static let width: CGFloat = 500
        static let plateHeight: CGFloat = 224
        static let listHeight: CGFloat = 410
        static let symbolTile: CGFloat = 34
        static let pillHeight: CGFloat = 22
        static let margin: CGFloat = 40
    }

    enum Inbox {
        static let width: CGFloat = 420
        static let listHeight: CGFloat = 480
        static let emptyHeight: CGFloat = 300
        static let tile: CGFloat = 32
        static let tileRadius: CGFloat = 9
        static let unreadDot: CGFloat = 7
        static let illustration: CGFloat = 72
        static let illustrationBadge: CGFloat = 24
        static let rowInset: CGFloat = 12
        static let listInset: CGFloat = 8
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
