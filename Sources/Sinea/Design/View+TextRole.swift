import SwiftUI

extension View {
    func textRole(_ role: TextRole) -> some View {
        font(role.font).tracking(role.tracking).lineSpacing(role.lineSpacing)
    }
}
