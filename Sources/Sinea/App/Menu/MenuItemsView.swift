import SwiftUI

struct MenuItemsView: View {
    let items: [MenuItem]

    var body: some View {
        ForEach(items) { item in
            row(item)
        }
    }

    @ViewBuilder
    private func row(_ item: MenuItem) -> some View {
        switch item.kind {
        case .action(let perform):
            Button(action: perform) { label(item) }
                .keyboardShortcut(item.shortcut)
                .disabled(!item.isEnabled)
        case .toggle(let isOn, let perform):
            Toggle(isOn: Binding(get: { isOn }, set: { _ in perform() })) { label(item) }
                .disabled(!item.isEnabled)
        case .submenu(let children):
            Menu {
                MenuItemsView(items: children)
            } label: {
                label(item)
            }
            .disabled(!item.isEnabled)
        case .note:
            Text(item.title)
        case .divider:
            Divider()
        }
    }

    @ViewBuilder
    private func label(_ item: MenuItem) -> some View {
        if let image = item.image {
            Label {
                Text(item.title)
            } icon: {
                Image(nsImage: image).renderingMode(item.tint == nil ? .template : .original)
            }
        } else {
            Text(item.title)
        }
    }
}
