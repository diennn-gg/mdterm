import AppKit

/// Opens a workspace folder in Visual Studio Code. VS Code focuses a window
/// that already has the folder open rather than opening a duplicate, so a
/// plain document open is the whole protocol.
@MainActor
enum VSCodeIntegration {
    static let bundleIdentifier = "com.microsoft.VSCode"

    /// The running copy first, so a second installed copy (such as a local
    /// build) never starts a parallel instance; otherwise Launch Services' pick.
    static var applicationURL: URL? {
        NSRunningApplication.runningApplications(withBundleIdentifier: bundleIdentifier)
            .first?.bundleURL
            ?? NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleIdentifier)
    }

    static func open(_ workspace: WorkspaceFolder) {
        guard let applicationURL else { return }
        let configuration = NSWorkspace.OpenConfiguration()
        configuration.activates = true
        NSWorkspace.shared.open(
            [URL(fileURLWithPath: workspace.path, isDirectory: true)],
            withApplicationAt: applicationURL,
            configuration: configuration
        ) { _, error in
            guard let error else { return }
            Task { @MainActor in
                NSAlert(error: error).runModal()
            }
        }
    }
}
