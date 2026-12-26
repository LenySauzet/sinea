import SwiftUI

nonisolated extension Motion {
    static let hoverIn = Animation.easeOut(duration: 0.12)
    static let hoverOut = Animation.easeOut(duration: 0.22)
    static let pressDown = Animation.spring(duration: 0.16, bounce: 0)
    static let pressUp = Animation.spring(duration: 0.34, bounce: 0.35)
    static let hoverScale: CGFloat = 1.025
    static let hoverGrow = Animation.easeOut(duration: 0.16)
    static let pressScale: CGFloat = 0.96
    static let rowPressScale: CGFloat = 0.985
    static let pressOpacity = 0.7
    static let focus = Animation.easeOut(duration: 0.12)
    static let selection = Animation.spring(duration: 0.36, bounce: 0.14)
    static let selectionDip: CGFloat = 0.94
    static let selectionDipDown: Double = 0.12
    static let selectionDipUp: Double = 0.3
    static let hoverTravel = Animation.spring(duration: 0.26, bounce: 0)
    static let hoverLinger = Duration.milliseconds(240)
    static let hoverTravelReach: CGFloat = 96
    static let segment = Animation.spring(duration: 0.28, bounce: 0)
    static let chip = Animation.easeInOut(duration: 0.15)
    static let pageOut = Animation.easeOut(duration: 0.1)
    static let pageIn = Animation.spring(duration: 0.3, bounce: 0).delay(0.04)
    static let pageRise: CGFloat = 4
    static let count = Animation.spring(duration: 0.45, bounce: 0)
    static let rowReveal = Animation.easeOut(duration: 0.15)
    static let layout = Animation.spring(duration: 0.28, bounce: 0)
    static let fadeIn = Animation.easeOut(duration: 0.18).delay(0.06)
    static let fadeOut = Animation.easeOut(duration: 0.1)
    static let swapIn = Animation.easeOut(duration: 0.16)
    static let toastIn = Animation.spring(duration: 0.34, bounce: 0)
    static let toastOut = Animation.easeIn(duration: 0.18)
    static let popoverIn = Animation.spring(duration: 0.24, bounce: 0)
    static let popoverOut = Animation.easeOut(duration: 0.12)
    static let popoverRestingScale: CGFloat = 0.96
    static let tooltipIn = Animation.easeOut(duration: 0.15)
    static let sheetIn = Animation.spring(duration: 0.32, bounce: 0)
    static let sheetOut = Animation.smooth(duration: 0.22)
    static let dismiss = Animation.spring(duration: 0.4, bounce: 0)
    static let plateFade = Animation.easeOut(duration: 0.3)
    static let state = Animation.smooth(duration: 0.22)
    static let page = Animation.spring(duration: 0.42, bounce: 0)
    static let grant = Animation.spring(duration: 0.36, bounce: 0.14)
    static let sidebar = Animation.spring(duration: 0.38, bounce: 0)
    static let sidebarLabelsOut = Animation.easeOut(duration: 0.09)
    static let sidebarLabelsIn = Animation.easeOut(duration: 0.2).delay(0.14)
    static let reduced = Animation.easeInOut(duration: 0.2)
    static let stagger: Double = 0.04
    static let tooltipDelay: Double = 0.4
    static let tooltipSkip: Double = 0.5
    static let toastDwell: Double = 3
    static let toastActionDwell: Double = 5
    static let copyConfirmation: Double = 1.2
    static let figureSettleDelay: Double = 0.3
    static let demoLoop: Double = 2.4
    static let gestureRest: Double = 0.8
    static let pollInterval = Duration.seconds(1)

    static func adaptive(_ animation: Animation, reduceMotion: Bool) -> Animation {
        reduceMotion ? reduced : animation
    }
}
