enum KeyCommand {
    case space
    case confirm
    case confirmOriginal
    case newline
    case dismiss
    case cycleSuggestion(backward: Bool)
    case edit(TextAction)
    case undo
    case redo
    case copy
    case cut
    case paste
}
