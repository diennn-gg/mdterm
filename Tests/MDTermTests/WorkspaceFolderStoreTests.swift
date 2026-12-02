import XCTest
@testable import MDTerm

@MainActor
final class WorkspaceFolderStoreTests: XCTestCase {
    private var root: URL!
    private var suiteNames: [String] = []

    override func setUpWithError() throws {
        root = FileManager.default.temporaryDirectory
            .appendingPathComponent("WorkspaceFolderStoreTests-\(UUID().uuidString)", isDirectory: true)
    }

    override func tearDown() {
        try? FileManager.default.removeItem(at: root)
        for name in suiteNames {
            UserDefaults().removePersistentDomain(forName: name)
        }
        super.tearDown()
    }

    private var fileURL: URL {
        root.appendingPathComponent("MDTerm/workspace-folders-v1.json")
    }

    private func makeDefaults() -> UserDefaults {
        let name = "WorkspaceFolderStoreTests-\(UUID().uuidString)"
        suiteNames.append(name)
        return UserDefaults(suiteName: name)!
    }

    func testDefaultURLSharesApplicationSupportFolderWithSnapshot() {
        let url = WorkspaceFolderStore.defaultFileURL

        XCTAssertEqual(url.lastPathComponent, "workspace-folders-v1.json")
        XCTAssertEqual(
            url.deletingLastPathComponent(),
            WorkspaceSnapshotStore.defaultFileURL.deletingLastPathComponent())
    }

    func testSaveThenLoadRoundTripsFolders() {
        let store = WorkspaceFolderStore(fileURL: fileURL)
        var folder = WorkspaceFolder(path: "/tmp/client")
        folder.name = "Client"

        store.save([folder])

        XCTAssertEqual(WorkspaceFolderStore(fileURL: fileURL).load(), [folder])
    }

    func testLoadReturnsNilWhenFileIsMissingOrMalformed() throws {
        let store = WorkspaceFolderStore(fileURL: fileURL)
        XCTAssertNil(store.load())

        try FileManager.default.createDirectory(
            at: fileURL.deletingLastPathComponent(),
            withIntermediateDirectories: true)
        try Data("not json".utf8).write(to: fileURL)
        XCTAssertNil(store.load())
    }

    /// The reported bug: a `.build` binary and the installed `.app` read
    /// different UserDefaults domains, so folders added in one vanished in the
    /// other while the shared terminal snapshot survived.
    func testFoldersAddedUnderOneDefaultsDomainAppearUnderAnother() {
        let devBuild = WorkspaceStore(
            defaults: makeDefaults(),
            folderStore: WorkspaceFolderStore(fileURL: fileURL))
        devBuild.addWorkspace(path: "/tmp/bookclubz-web")

        let installedApp = WorkspaceStore(
            defaults: makeDefaults(),
            folderStore: WorkspaceFolderStore(fileURL: fileURL))

        XCTAssertEqual(installedApp.workspaces.map(\.path), ["/tmp/bookclubz-web"])
    }

    func testMigratesFoldersFromUserDefaultsWhenFileIsMissing() throws {
        let defaults = makeDefaults()
        let folder = WorkspaceFolder(path: "/tmp/legacy")
        defaults.set(try JSONEncoder().encode([folder]), forKey: "edev.workspace.folders")

        let store = WorkspaceStore(
            defaults: defaults,
            folderStore: WorkspaceFolderStore(fileURL: fileURL))

        XCTAssertEqual(store.workspaces, [folder])
        XCTAssertEqual(WorkspaceFolderStore(fileURL: fileURL).load(), [folder])
    }

    func testSharedFileTakesPrecedenceOverUserDefaults() throws {
        let defaults = makeDefaults()
        defaults.set(
            try JSONEncoder().encode([WorkspaceFolder(path: "/tmp/stale")]),
            forKey: "edev.workspace.folders")
        let shared = WorkspaceFolder(path: "/tmp/shared")
        WorkspaceFolderStore(fileURL: fileURL).save([shared])

        let store = WorkspaceStore(
            defaults: defaults,
            folderStore: WorkspaceFolderStore(fileURL: fileURL))

        XCTAssertEqual(store.workspaces, [shared])
    }

    func testRemovingLastFolderPersistsEmptyListInsteadOfRemigrating() {
        let defaults = makeDefaults()
        let first = WorkspaceStore(
            defaults: defaults,
            folderStore: WorkspaceFolderStore(fileURL: fileURL))
        first.addWorkspace(path: "/tmp/only")
        first.removeWorkspace(first.workspaces[0].id)

        let reopened = WorkspaceStore(
            defaults: defaults,
            folderStore: WorkspaceFolderStore(fileURL: fileURL))

        XCTAssertTrue(reopened.workspaces.isEmpty)
    }
}
