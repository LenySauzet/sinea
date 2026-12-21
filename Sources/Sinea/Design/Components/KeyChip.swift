import SwiftUI

struct KeyChip: View {
    let label: String
    var role = TextRole.keycap

    init(_ label: String, role: TextRole = .keycap) {
        self.label = label
        self.role = role
    }

    var body: some View {
        Text(label)
            .textRole(role)
            .foregroundStyle(Palette.Ink.primary)
            .padding(.horizontal, 5)
            .frame(minWidth: 20, minHeight: 20)
            .background(RoundedRectangle(cornerRadius: Radius.chip, style: .continuous).fill(Palette.Surface.raised))
            .overlay(RoundedRectangle(cornerRadius: Radius.chip, style: .continuous).strokeBorder(Palette.Line.hairline, lineWidth: 0.5))
    }
}
