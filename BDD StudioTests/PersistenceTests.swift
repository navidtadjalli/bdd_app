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

    func testWorkspaceStoreLoadReturnsFreshWorkspaceWhenFileIsMissing() throws {
        let rootURL = makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: rootURL) }
        let fresh = Workspace.empty(idGenerator: { self.uuid("00000000-0000-0000-0000-000000000101") })
        let store = WorkspaceStore(baseDirectory: rootURL, emptyWorkspace: { fresh })

        let result = try store.load()

        XCTAssertEqual(result.workspace, fresh)
        XCTAssertNil(result.diagnostic)
    }

    func testWorkspaceStoreLoadReturnsFreshWorkspaceWhenFileIsEmpty() throws {
        let rootURL = makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: rootURL) }
        let fresh = Workspace.empty(idGenerator: { self.uuid("00000000-0000-0000-0000-000000000102") })
        let store = WorkspaceStore(baseDirectory: rootURL, emptyWorkspace: { fresh })
        FileManager.default.createFile(atPath: store.workspaceURL.path, contents: Data())

        let result = try store.load()

        XCTAssertEqual(result.workspace, fresh)
        XCTAssertNil(result.diagnostic)
    }

    func testWorkspaceStoreLoadMovesCorruptWorkspaceToBackupAndReturnsDiagnostic() throws {
        let rootURL = makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: rootURL) }
        let fresh = Workspace.empty(idGenerator: { self.uuid("00000000-0000-0000-0000-000000000103") })
        let backupURL = rootURL.appendingPathComponent("Backups/workspace.recovered.json")
        let store = WorkspaceStore(
            baseDirectory: rootURL,
            emptyWorkspace: { fresh },
            backupURL: { _ in backupURL }
        )
        let corruptData = Data("not-json".utf8)
        FileManager.default.createFile(atPath: store.workspaceURL.path, contents: corruptData)

        let result = try store.load()

        XCTAssertEqual(result.workspace, fresh)
        XCTAssertEqual(result.diagnostic, .init(message: "Recovered from corrupt workspace data.", backupURL: backupURL))
        XCTAssertFalse(FileManager.default.fileExists(atPath: store.workspaceURL.path))
        XCTAssertEqual(try Data(contentsOf: backupURL), corruptData)
    }

    func testWorkspaceStoreLoadRejectsFutureSchemaVersion() throws {
        let rootURL = makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: rootURL) }
        let store = WorkspaceStore(baseDirectory: rootURL)
        let data = Data(
            """
            {
              "id": "00000000-0000-0000-0000-000000000104",
              "schemaVersion": 99,
              "features": [],
              "preferences": { "id": "preferences" }
            }
            """.utf8
        )
        FileManager.default.createFile(atPath: store.workspaceURL.path, contents: data)

        XCTAssertThrowsError(try store.load()) { error in
            XCTAssertEqual(error as? WorkspaceMigrationPlan.MigrationError, .unsupportedSchemaVersion(99))
        }
        XCTAssertTrue(FileManager.default.fileExists(atPath: store.workspaceURL.path))
    }

    func testWorkspaceStoreLoadRejectsMissingMigration() throws {
        let rootURL = makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: rootURL) }
        let store = WorkspaceStore(
            baseDirectory: rootURL,
            migrationPlan: WorkspaceMigrationPlan(
                currentVersion: 1,
                schemaVersion: { data in
                    (try JSONSerialization.jsonObject(with: data) as? [String: Any])?["schemaVersion"] as? Int ?? 0
                }
            )
        )
        FileManager.default.createFile(
            atPath: store.workspaceURL.path,
            contents: Data(
                """
                {
                  "id": "00000000-0000-0000-0000-000000000104",
                  "features": []
                }
                """.utf8
            )
        )

        XCTAssertThrowsError(try store.load()) { error in
            XCTAssertEqual(error as? WorkspaceMigrationPlan.MigrationError, .missingMigration(0))
        }
    }

    func testWorkspaceStoreLoadRejectsNonAdvancingMigration() throws {
        let rootURL = makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: rootURL) }
        let store = WorkspaceStore(
            baseDirectory: rootURL,
            migrationPlan: WorkspaceMigrationPlan(
                currentVersion: 1,
                schemaVersion: { data in
                    (try JSONSerialization.jsonObject(with: data) as? [String: Any])?["schemaVersion"] as? Int ?? 0
                },
                migrations: [
                    0: { $0 }
                ]
            )
        )
        FileManager.default.createFile(
            atPath: store.workspaceURL.path,
            contents: Data(
                """
                {
                  "id": "00000000-0000-0000-0000-000000000104",
                  "features": []
                }
                """.utf8
            )
        )

        XCTAssertThrowsError(try store.load()) { error in
            XCTAssertEqual(error as? WorkspaceMigrationPlan.MigrationError, .nonAdvancingMigration(from: 0, to: 0))
        }
    }

    func testWorkspaceStoreLoadAppliesInjectedMigrationBeforeDecode() throws {
        let rootURL = makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: rootURL) }
        let store = WorkspaceStore(
            baseDirectory: rootURL,
            migrationPlan: WorkspaceMigrationPlan(
                currentVersion: 1,
                schemaVersion: { data in
                    (try JSONSerialization.jsonObject(with: data) as? [String: Any])?["schemaVersion"] as? Int ?? 0
                },
                migrations: [
                    0: { data in
                        guard var object = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
                            throw CocoaError(.coderInvalidValue)
                        }
                        object["schemaVersion"] = 1
                        object["preferences"] = ["id": "preferences"]
                        return try JSONSerialization.data(withJSONObject: object)
                    }
                ]
            )
        )
        FileManager.default.createFile(
            atPath: store.workspaceURL.path,
            contents: Data(
                """
                {
                  "id": "00000000-0000-0000-0000-000000000105",
                  "features": []
                }
                """.utf8
            )
        )

        let result = try store.load()

        XCTAssertEqual(result.workspace.id, uuid("00000000-0000-0000-0000-000000000105"))
        XCTAssertEqual(result.workspace.schemaVersion, 1)
        XCTAssertEqual(result.workspace.preferences.id, "preferences")
        XCTAssertNil(result.diagnostic)
    }

    func testWorkspaceStoreLoadSanitizesStalePersistedNavigation() throws {
        let rootURL = makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: rootURL) }
        let featureID = uuid("00000000-0000-0000-0000-000000000106")
        let scenarioID = uuid("00000000-0000-0000-0000-000000000107")
        let staleFeatureID = uuid("00000000-0000-0000-0000-000000000108")
        let staleScenarioID = uuid("00000000-0000-0000-0000-000000000109")
        let workspace = Workspace(
            id: uuid("00000000-0000-0000-0000-00000000010A"),
            features: [
                Feature(
                    id: featureID,
                    name: "Checkout",
                    scenarios: [Scenario(id: scenarioID, name: "Happy path")]
                )
            ],
            preferences: Preferences(
                id: Preferences.defaultID,
                navigation: WorkspaceNavigationState(
                    selection: WorkspaceSelection(featureID: featureID, scenarioID: staleScenarioID),
                    expandedFeatureIDs: [featureID, staleFeatureID],
                    expandedScenarioIDs: [scenarioID, staleScenarioID]
                )
            )
        )
        let store = WorkspaceStore(baseDirectory: rootURL)
        try store.save(workspace)

        let result = try store.load()

        XCTAssertEqual(result.workspace.preferences.navigation.selection, WorkspaceSelection(featureID: featureID, scenarioID: nil))
        XCTAssertEqual(result.workspace.preferences.navigation.expandedFeatureIDs, [featureID])
        XCTAssertEqual(result.workspace.preferences.navigation.expandedScenarioIDs, [scenarioID])
    }

    func testWorkspaceStoreLoadSanitizesNavigationWithDuplicateFeatureIDs() throws {
        let rootURL = makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: rootURL) }
        let duplicateFeatureID = uuid("00000000-0000-0000-0000-000000000113")
        let firstScenarioID = uuid("00000000-0000-0000-0000-000000000114")
        let secondScenarioID = uuid("00000000-0000-0000-0000-000000000115")
        let workspace = Workspace(
            id: uuid("00000000-0000-0000-0000-000000000116"),
            features: [
                Feature(id: duplicateFeatureID, name: "One", scenarios: [Scenario(id: firstScenarioID, name: "A")]),
                Feature(id: duplicateFeatureID, name: "Two", scenarios: [Scenario(id: secondScenarioID, name: "B")])
            ],
            preferences: Preferences(
                id: Preferences.defaultID,
                navigation: WorkspaceNavigationState(
                    selection: WorkspaceSelection(featureID: duplicateFeatureID, scenarioID: secondScenarioID),
                    expandedFeatureIDs: [duplicateFeatureID],
                    expandedScenarioIDs: [firstScenarioID, secondScenarioID]
                )
            )
        )
        let store = WorkspaceStore(baseDirectory: rootURL)
        try store.save(workspace)

        let result = try store.load()

        XCTAssertEqual(result.workspace.preferences.navigation.selection, WorkspaceSelection(featureID: duplicateFeatureID, scenarioID: secondScenarioID))
        XCTAssertEqual(result.workspace.preferences.navigation.expandedFeatureIDs, [duplicateFeatureID])
        XCTAssertEqual(result.workspace.preferences.navigation.expandedScenarioIDs, [firstScenarioID, secondScenarioID])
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

    func testAutosaveCoordinatorFlushExecutesLatestPendingWorkspaceImmediately() {
        let first = makeWorkspace(id: uuid("00000000-0000-0000-0000-0000000000E1"))
        let second = makeWorkspace(id: uuid("00000000-0000-0000-0000-0000000000F1"))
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
        coordinator.flush()
        scheduledTasks.forEach { $0.run() }

        XCTAssertEqual(savedWorkspaces, [second])
    }

    func testLifecycleObserverFlushesAutosaveOnDefaultLifecycleNotifications() {
        let center = NotificationCenter()
        var scheduledTasks: [ScheduledTask] = []
        var savedIDs: [UUID] = []
        let coordinator = AutosaveCoordinator(
            delay: 5,
            operation: { savedIDs.append($0.id) },
            scheduler: { _, operation in
                let task = ScheduledTask(operation: operation)
                scheduledTasks.append(task)
                return task
            }
        )
        let observer = AppLifecycleObserver(center: center) {
            coordinator.flush()
        }
        let first = makeWorkspace(id: uuid("00000000-0000-0000-0000-000000000111"))
        let second = makeWorkspace(id: uuid("00000000-0000-0000-0000-000000000112"))

        withExtendedLifetime(observer) {
            coordinator.scheduleSave(for: first)
            center.post(name: AppLifecycleObserver.defaultNotificationNames[0], object: nil)
            coordinator.scheduleSave(for: second)
            center.post(name: AppLifecycleObserver.defaultNotificationNames[1], object: nil)
        }
        scheduledTasks.forEach { $0.run() }

        XCTAssertEqual(savedIDs, [first.id, second.id])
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
            preferences: Preferences(id: Preferences.defaultID)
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
