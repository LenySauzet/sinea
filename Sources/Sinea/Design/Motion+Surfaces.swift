import SwiftUI

nonisolated extension Motion {
    static let hover = Animation.easeOut(duration: 0.12)
    static let press = Animation.snappy(duration: 0.12)
    static let state = Animation.smooth(duration: 0.22)
    static let page = Animation.spring(duration: 0.42, bounce: 0)
    static let grant = Animation.spring(duration: 0.36, bounce: 0.14)
    static let count = Animation.smooth(duration: 0.7)
    static let reduced = Animation.easeInOut(duration: 0.2)
    static let stagger: Double = 0.04
    static let gestureLoop: Double = 2.6
    static let gestureRest: Double = 0.8
    static let pollInterval = Duration.seconds(1)

    static func adaptive(_ animation: Animation, reduceMotion: Bool) -> Animation {
        reduceMotion ? reduced : animation
    }
}
