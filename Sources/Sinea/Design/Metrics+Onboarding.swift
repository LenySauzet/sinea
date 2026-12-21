import CoreGraphics

nonisolated extension Metrics {
    enum Onboarding {
        static let size = CGSize(width: 640, height: 520)
        static let contentWidth: CGFloat = 460
        static let stageSize = CGSize(width: 460, height: 210)
        static let topBarHeight: CGFloat = 32
        static let titleInset: CGFloat = 28
        static let footerInset = CGSize(width: 24, height: 20)
        static let stepMark = CGSize(width: 14, height: 4)
        static let currentStepMarkWidth: CGFloat = 22
    }
}
