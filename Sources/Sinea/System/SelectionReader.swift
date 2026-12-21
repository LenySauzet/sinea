import ApplicationServices

enum SelectionReader {
    private static let timeout: Float = 0.15

    static func selectedText() -> String? {
        let system = AXUIElementCreateSystemWide()
        AXUIElementSetMessagingTimeout(system, timeout)
        guard let focused = value(of: kAXFocusedUIElementAttribute, in: system), CFGetTypeID(focused) == AXUIElementGetTypeID() else {
            return nil
        }
        let element = focused as! AXUIElement
        var isEditable = DarwinBoolean(false)
        guard AXUIElementIsAttributeSettable(element, kAXSelectedTextAttribute as CFString, &isEditable) == .success, isEditable.boolValue
        else { return nil }
        guard let text = value(of: kAXSelectedTextAttribute, in: element) as? String, text.contains(where: { !$0.isWhitespace }) else {
            return nil
        }
        return text
    }

    private static func value(of attribute: String, in element: AXUIElement) -> CFTypeRef? {
        var value: CFTypeRef?
        return AXUIElementCopyAttributeValue(element, attribute as CFString, &value) == .success ? value : nil
    }
}
