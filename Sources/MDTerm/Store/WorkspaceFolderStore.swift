import Foundation

/// Durable sidebar workspace folders, stored beside the terminal snapshot.
///
/// UserDefaults is keyed by process identity: an unbundled `.build` binary
/// writes `~/Library/Preferences/MDTerm.plist`, the packaged app writes
/// `com.mdterm.app`. The snapshot file is shared by both, so keeping folders in
/// UserDefaults let a launch of the other binary see sessions whose workspace
/// had "vanished" and detach them. A fixed Application Support file keeps both
/// sources of durable state in the same place.
@MainActor
final class WorkspaceFolderStore {
    nonisolated static var defaultFileURL: URL {
        WorkspaceSnapshotStore.defaultFileURL
            .deletingLastPathComponent()
            .appendingPathComponent("workspace-folders-v1.json", isDirectory: false)
    }

    private let fileURL: URL

    init(fileURL: URL = WorkspaceFolderStore.defaultFileURL) {
        self.fileURL = fileURL
    }

    var containsStoredFolders: Bool {
        FileManager.default.fileExists(atPath: fileURL.path)
    }

    /// `nil` when the file is missing or unreadable, so the caller can fall back
    /// to (and migrate) the legacy UserDefaults copy.
    func load() -> [WorkspaceFolder]? {
        guard let data = try? Data(contentsOf: fileURL) else { return nil }
        return try? JSONDecoder().decode([WorkspaceFolder].self, from: data)
    }

    func save(_ folders: [WorkspaceFolder]) {
        guard let data = try? JSONEncoder().encode(folders) else { return }
        do {
            try FileManager.default.createDirectory(
                at: fileURL.deletingLastPathComponent(),
                withIntermediateDirectories: true)
            try data.write(to: fileURL, options: .atomic)
        } catch {
            // Never block the UI on persistence; the atomic write leaves the
            // previous file intact.
        }
    }
}
