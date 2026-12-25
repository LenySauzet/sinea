import SwiftUI

nonisolated struct HubPopoverKey: PreferenceKey {
    static var defaultValue: HubPopoverRequest? { nil }

    static func reduce(value: inout HubPopoverRequest?, nextValue: () -> HubPopoverRequest?) {
        value = value ?? nextValue()
    }
}
