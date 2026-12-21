enum WordOrder: Hashable {
    case name
    case uses
    case added

    var caption: String {
        switch self {
        case .name: "Sorted by name"
        case .uses: "Sorted by uses"
        case .added: "Sorted by date added"
        }
    }
}
