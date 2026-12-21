import SwiftUI

extension View {
    func toastHost(_ host: ToastHost) -> some View {
        overlay(alignment: .bottom) { ToastLayer(host: host) }
            .environment(host)
    }
}
