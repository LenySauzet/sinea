import SwiftUI

extension View {
    func pageEntrance(_ order: Int) -> some View {
        modifier(PageEntrance(order: order))
    }
}
