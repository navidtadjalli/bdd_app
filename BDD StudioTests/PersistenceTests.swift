import Dispatch
import Foundation
import XCTest
@testable import BDD_Studio

final class PersistenceTests: XCTestCase {
    func testWorkspaceStoreResolvesApplicationSupportPath() {
        let store = WorkspaceStore()
        let expectedURL = FileManager.default
            .urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("BDD Studio", isDirectory: true)
            .appendingPathComponent("workspace.json")

        XCTAssertEqual(store.workspaceURL, expectedURL)
    }

    func testWorkspaceStoreCreatesDirectoryAndRoundTripsSavedWorkspace() throws {
        let rootURL = makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: rootURL) }

        let store = WorkspaceStore(baseDirectory: rootURL.appendingPathComponent("BDD Studio", isDirectory: true))
        let workspace = makeWorkspace()

        try store.save(workspace)

        XCTAssertTrue(FileManager.default.fileExists(atPath: store.workspaceURL.deletingLastPathComponent().path))
        let data = try Data(contentsOf: store.workspaceURL)
        let decoded = try JSONDecoder().decode(Workspace.self, from: data)
        XCTAssertEqual(decoded, workspace)
    }

    func testWorkspaceStoreUsesAtomicWriteOption() throws {
        final class WriteCapture {
            var options: Data.WritingOptions?
            var url: URL?
        }

        let capture = WriteCapture()
        let rootURL = makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: rootURL) }

        let store = WorkspaceStore(
            baseDirectory: rootURL.appendingPathComponent("BDD Studio", isDirectory: true),
            writer: { data, url, options in
                capture.options = options
                capture.url = url
                try data.write(to: url)
            }
        )

        try store.save(makeWorkspace())

        XCTAssertEqual(capture.options, .atomic)
        XCTAssertEqual(capture.url, store.workspaceURL)
    }

    func testAutosaveCoordinatorCoalescesPendingSaves() {
        let first = makeWorkspace(id: uuid("00000000-0000-0000-0000-0000000000A1"))
        let second = makeWorkspace(id: uuid("00000000-0000-0000-0000-0000000000B1"))
        var scheduledTasks: [ScheduledTask] = []
        var savedWorkspaces: [Workspace] = []

        let coordinator = AutosaveCoordinator(
            delay: 5,
            operation: { savedWorkspaces.append($0) },
            scheduler: { _, operation in
                let task = ScheduledTask(operation: operation)
                scheduledTasks.append(task)
                return task
            }
        )

        coordinator.scheduleSave(for: first)
        coordinator.scheduleSave(for: second)

        XCTAssertEqual(scheduledTasks.count, 2)
        XCTAssertTrue(scheduledTasks[0].isCancelled)
        scheduledTasks[0].run()
        XCTAssertTrue(savedWorkspaces.isEmpty)

        scheduledTasks[1].run()
        XCTAssertEqual(savedWorkspaces, [second])
    }

    func testAutosaveCoordinatorDefaultSchedulerSkipsCancelledSave() {
        let first = makeWorkspace(id: uuid("00000000-0000-0000-0000-0000000000C1"))
        let second = makeWorkspace(id: uuid("00000000-0000-0000-0000-0000000000D1"))
        let firstSave = expectation(description: "first save should be cancelled")
        let secondSave = expectation(description: "second save executes")
        let queue = DispatchQueue(label: "PersistenceTests.Autosave")
        let lock = NSLock()
        var savedWorkspaces: [Workspace] = []

        firstSave.isInverted = true

        let coordinator = AutosaveCoordinator(
            delay: 0.05,
            queue: queue,
            operation: { workspace in
                lock.lock()
                savedWorkspaces.append(workspace)
                lock.unlock()

                if workspace.id == first.id {
                    firstSave.fulfill()
                } else if workspace.id == second.id {
                    secondSave.fulfill()
                }
            }
        )

        coordinator.scheduleSave(for: first)
        coordinator.scheduleSave(for: second)

        wait(for: [secondSave, firstSave], timeout: 0.25)

        lock.lock()
        let savedIDs = savedWorkspaces.map(\.id)
        lock.unlock()
        XCTAssertEqual(savedIDs, [second.id])
    }

    private func makeWorkspace(id: UUID? = nil) -> Workspace {
        Workspace(
            id: id ?? uuid("00000000-0000-0000-0000-000000000001"),
            features: [
                Feature(
                    id: uuid("00000000-0000-0000-0000-000000000002"),
                    name: "Checkout"
                )
            ],
            preferences: Preferences(id: "preferences")
        )
    }

    private func makeTemporaryDirectory() -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try! FileManager.default.createDirectory(at: url, withIntermediateDirectories: true, attributes: nil)
        return url
    }

    private func uuid(_ value: String) -> UUID {
        UUID(uuidString: value)!
    }
}
