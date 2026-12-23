import SwiftUI

nonisolated extension Motion {
    static let checkFill = Animation.spring(duration: 0.36, bounce: 0.4)
    static let checkStroke = Animation.easeOut(duration: 0.28).delay(0.12)
    static let checklistProgress = Animation.spring(duration: 0.7, bounce: 0)
    static let checklistSheen = Animation.easeInOut(duration: 1.1).delay(0.3)
    static let checklistOut = Animation.spring(duration: 0.5, bounce: 0)
    static let celebrationDwell = Duration.milliseconds(2_800)
}
