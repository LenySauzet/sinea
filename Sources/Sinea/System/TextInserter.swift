import AppKit
import Carbon.HIToolbox

final class TextInserter {
    enum Outcome {
        case pasted
        case copiedOnly
    }

    private static let pasteDelay = Duration.milliseconds(80)
    private static let restoreDelay = Duration.milliseconds(600)

    static var canInsert: Bool {
        CGPreflightPostEventAccess()
    }

    @discardableResult
    static func requestAccess() -> Bool {
        CGRequestPostEventAccess()
    }

    func insert(_ text: String) -> Outcome {
        let pasteboard = NSPasteboard.general
        let previousContents = PasteboardSnapshot(of: pasteboard)
        pasteboard.clearContents()
        let item = NSPasteboardItem()
        item.setString(text, forType: .string)
        item.setData(Data(), forType: .transient)
        pasteboard.writeObjects([item])

        guard Self.canInsert else { return .copiedOnly }
        let changeCount = pasteboard.changeCount
        Task {
            try? await Task.sleep(for: Self.pasteDelay)
            Self.postPasteShortcut()
            try? await Task.sleep(for: Self.restoreDelay)
            if pasteboard.changeCount == changeCount {
                previousContents.restore(to: pasteboard)
            }
        }
        return .pasted
    }

    private static func postPasteShortcut() {
        let source = CGEventSource(stateID: .combinedSessionState)
        for isKeyDown in [true, false] {
            let event = CGEvent(keyboardEventSource: source, virtualKey: CGKeyCode(kVK_ANSI_V), keyDown: isKeyDown)
            event?.flags = .maskCommand
            event?.post(tap: .cgAnnotatedSessionEventTap)
        }
    }
}

private struct PasteboardSnapshot {
    private let items: [[NSPasteboard.PasteboardType: Data]]

    init(of pasteboard: NSPasteboard) {
        items = (pasteboard.pasteboardItems ?? []).map { item in
            Dictionary(uniqueKeysWithValues: item.types.compactMap { type in item.data(forType: type).map { (type, $0) } })
        }
    }

    func restore(to pasteboard: NSPasteboard) {
        guard !items.isEmpty else { return }
        pasteboard.clearContents()
        pasteboard.writeObjects(
            items.map { contents in
                let item = NSPasteboardItem()
                for (type, data) in contents { item.setData(data, forType: type) }
                return item
            })
    }
}

private extension NSPasteboard.PasteboardType {
    static let transient = Self("org.nspasteboard.TransientType")
}
