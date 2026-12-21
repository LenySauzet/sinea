import SwiftUI

nonisolated extension Motion {
    static let scene = Animation.spring(duration: 1.6, bounce: 0)
    static let pageEnter = Animation.spring(duration: 0.55, bounce: 0).delay(0.08)
    static let pageExit = Animation.spring(duration: 0.34, bounce: 0)
}
