import AppKit

enum DataExport {
    static let failure = "Couldn’t export to this folder. Choose another location."

    static func run(_ data: DataStore) async -> Bool {
        let panel = NSSavePanel()
        panel.nameFieldStringValue = "Sinea Data"
        panel.canCreateDirectories = true
        panel.message = "Sinea saves a folder with all its files."
        panel.prompt = "Export"
        guard panel.runModal() == .OK, let folder = panel.url else { return true }
        do {
            try await data.export(to: folder)
            NSWorkspace.shared.activateFileViewerSelecting([folder])
            return true
        } catch {
            return false
        }
    }
}
