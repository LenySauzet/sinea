import SwiftUI

struct SettingsToggle<Accessory: View>: View {
    let title: String
    var detail: String?
    @Binding var isOn: Bool
    @ViewBuilder let accessory: Accessory

    init(_ title: String, detail: String? = nil, isOn: Binding<Bool>, @ViewBuilder accessory: () -> Accessory) {
        self.title = title
        self.detail = detail
        _isOn = isOn
        self.accessory = accessory()
    }

    var body: some View {
        SettingsRow {
            SettingsLabel(title: title, detail: detail).accessibilityHidden(true)
        } trailing: {
            accessory
            Toggle(title, isOn: $isOn)
                .toggleStyle(.switch)
                .labelsHidden()
                .accessibilityHint(detail ?? "")
        }
    }
}

extension SettingsToggle where Accessory == EmptyView {
    init(_ title: String, detail: String? = nil, isOn: Binding<Bool>) {
        self.init(title, detail: detail, isOn: isOn) { EmptyView() }
    }
}
