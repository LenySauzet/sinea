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
        static let welcomeRibbons = 52
        static let driftPeriod: Double = 24
        static let plateFade: CGFloat = 0.62
    }
}
