import SwiftUI

struct SidebarSelection: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Radius.row, style: .continuous)
        shape
            .fill(colorScheme == .dark ? Color.white.opacity(0.075) : Color.black.opacity(0.06))
            .overlay(shape.strokeBorder(colorScheme == .dark ? Color.white.opacity(0.06) : Color.black.opacity(0.04), lineWidth: 0.5))
    }
}
