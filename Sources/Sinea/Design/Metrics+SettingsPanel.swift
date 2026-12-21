import CoreGraphics

nonisolated extension Metrics {
    enum SettingsPanel {
        static let size = CGSize(width: 800, height: 580)
        static let margin = CGSize(width: 24, height: 44)
        static let sidebarWidth: CGFloat = 204
        static let contentInset: CGFloat = 36
        static let rowInset: CGFloat = 16
        static let groupGap: CGFloat = 22
        static let radius: CGFloat = 18
        static let restingScale: CGFloat = 0.97

        static func fitted(in available: CGSize) -> CGSize {
            CGSize(
                width: min(size.width, available.width - 2 * margin.width),
                height: min(size.height, available.height - 2 * margin.height))
        }
    }
}
