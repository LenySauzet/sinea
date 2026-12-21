import SwiftUI

nonisolated struct GesturePhaseKey: PreferenceKey {
    static let defaultValue = GesturePhase()

    static func reduce(value: inout GesturePhase, nextValue: () -> GesturePhase) {
        value = nextValue()
    }
}
