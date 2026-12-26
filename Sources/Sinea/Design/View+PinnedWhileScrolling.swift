import SwiftUI

extension View {
    func pinnedWhileScrolling(below top: CGFloat, within height: CGFloat) -> some View {
        visualEffect { content, proxy in
            let frame = proxy.frame(in: .scrollView(axis: .vertical))
            let travel = max(height - frame.height, 0)
            return content.offset(y: min(max(top - frame.minY, 0), travel))
        }
    }
}
