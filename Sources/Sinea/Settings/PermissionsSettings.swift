import SwiftUI

struct PermissionsSettings: View {
    let permissions: PermissionCenter

    var body: some View {
        Form {
            Section(permissions.accessibilityPaneName) {
                ForEach([Capability.pasting, .selectionImport, .pointerControl]) { capability in
                    row(capability)
                }
            }
            Section("Features") {
                ForEach([Capability.trackpadContacts, .cleanUp, .wholeSentenceModel, .loginItem]) { capability in
                    row(capability)
                }
            }
        }
    }

    private func row(_ capability: Capability) -> some View {
        let status = permissions.status(of: capability)
        return LabeledContent {
            if status.isGranted {
                Text("Allowed").foregroundStyle(.secondary)
            } else if capability.pane != nil {
                Button("Open System Settings") { permissions.resolve(capability) }
            }
        } label: {
            Label {
                Text(capability.title)
                Text(status.reason ?? capability.purpose)
            } icon: {
                Image(systemName: status.isGranted ? Symbol.granted : Symbol.missing)
                    .foregroundStyle(status.isGranted ? Palette.Signal.success : Palette.Signal.warning)
            }
        }
    }
}
