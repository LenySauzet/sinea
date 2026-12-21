import CoreGraphics

nonisolated extension Metrics {
    enum Onboarding {
        static let size = CGSize(width: 680, height: 580)
        static let contentWidth: CGFloat = 500
        static let stageSize = CGSize(width: 500, height: 220)
        static let topBarHeight: CGFloat = 48
        static let titleInset: CGFloat = 18
        static let footerInset = CGSize(width: 24, height: 22)
        static let stepMark = CGSize(width: 6, height: 6)
        static let currentStepMarkWidth: CGFloat = 22
        static let welcomeIcon: CGFloat = 104
        static let footerHeight: CGFloat = 52
        static let welcomeLift: CGFloat = 70
        static let silkBleed: CGFloat = 60
        static let silkGrain: Double = 0.7
        static let pageBlur: CGFloat = 8
        static let pageScale: CGFloat = 0.02
    }
}
