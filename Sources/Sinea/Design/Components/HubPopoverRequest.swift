import SwiftUI

struct HubPopoverRequest {
    let label: String
    let alignment: HorizontalAlignment
    let anchor: Anchor<CGRect>
    let content: AnyView
    let dismiss: () -> Void
}
