import SwiftUI

extension View {
    func slidingNumber(_ value: Double) -> some View {
        modifier(SlidingNumber(value: value))
    }
}
