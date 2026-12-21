import SwiftUI

struct SettingsRow<Label: View, Trailing: View>: View {
    @ViewBuilder let label: Label
    @ViewBuilder let trailing: Trailing

    init(@ViewBuilder label: () -> Label, @ViewBuilder trailing: () -> Trailing) {
        self.label = label()
        self.trailing = trailing()
    }

    var body: some View {
        HStack(alignment: .center, spacing: Space.l) {
            label.frame(maxWidth: .infinity, alignment: .leading)
            trailing
        }
        .padding(.horizontal, Metrics.SettingsWindow.rowInset)
        .padding(.vertical, 11)
        .frame(minHeight: 44)
    }
}

extension SettingsRow where Label == SettingsLabel {
    init(_ title: String, detail: String? = nil, warning: Bool = false, @ViewBuilder trailing: () -> Trailing) {
        self.init(label: { SettingsLabel(title: title, detail: detail, warning: warning) }, trailing: trailing)
    }
}
