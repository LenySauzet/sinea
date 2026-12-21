import SwiftUI

extension View {
    func displayRole(_ role: DisplayRole) -> some View {
        font(role.font).tracking(role.tracking)
    }
}
