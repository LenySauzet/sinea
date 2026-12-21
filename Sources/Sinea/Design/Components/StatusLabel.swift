import SwiftUI

struct StatusLabel: View {
    enum Status: Equatable {
        case success
        case warning
        case neutral
        case checking
    }

    let title: String
    let status: Status

    init(_ title: String, status: Status) {
        self.title = title
        self.status = status
    }

    var body: some View {
        HStack(spacing: Space.s) {
            StatusSymbol(status: status)
            Text(title)
                .foregroundStyle(status == .success ? Palette.Ink.primary : Palette.Ink.secondary)
        }
    }
}
