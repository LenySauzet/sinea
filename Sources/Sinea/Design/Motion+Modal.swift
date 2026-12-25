import SwiftUI

nonisolated extension Motion {
    static let modalIn = Animation.spring(duration: 0.46, bounce: 0.14)
    static let modalOut = Animation.easeIn(duration: 0.16)
    static let modalScrimIn = Animation.easeOut(duration: 0.32)
    static let modalScrimOut = Animation.easeOut(duration: 0.18)
    static let modalRestingScale = 0.96
    static let modalLeavingScale = 0.98
    static let modalBlur = 8.0
    static let modalRowIn = Animation.spring(duration: 0.5, bounce: 0)
    static let modalRowDelay = 0.14
    static let modalRowStagger = 0.05
    static let modalRowTravel: CGFloat = 10

    static func modalRow(_ index: Int) -> Animation {
        modalRowIn.delay(modalRowDelay + Double(index) * modalRowStagger)
    }
}
