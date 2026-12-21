import SwiftUI

struct DestructiveConfirmation: Identifiable {
    let title: String
    let message: String
    let verb: String
    let perform: () -> Void

    var id: String { title }
}
