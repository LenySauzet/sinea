protocol KeyCaptureHandler: AnyObject {
    func handle(_ command: KeyCommand)
    func insert(_ text: String)
    func compose(_ text: String?)
}
