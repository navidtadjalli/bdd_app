import AppKit
import Foundation

struct WorkspaceMigrationPlan {
    enum MigrationError: Error, Equatable {
        case unsupportedSchemaVersion(Int)
        case missingMigration(Int)
        case nonAdvancingMigration(from: Int, to: Int)
    }

    typealias Migration = (Data) throws -> Data

    let currentVersion: Int
    let schemaVersion: (Data) throws -> Int
    let migrations: [Int: Migration]

    init(
        currentVersion: Int = Workspace.currentSchemaVersion,
        schemaVersion: @escaping (Data) throws -> Int = Self.readSchemaVersion,
        migrations: [Int: Migration] = [:]
    ) {
        self.currentVersion = currentVersion
        self.schemaVersion = schemaVersion
        self.migrations = migrations
    }

    func migrate(_ data: Data) throws -> Data {
        var version = try schemaVersion(data)
        guard version <= currentVersion else { throw MigrationError.unsupportedSchemaVersion(version) }
        var migrated = data
        while version < currentVersion {
            guard let migration = migrations[version] else { throw MigrationError.missingMigration(version) }
            migrated = try migration(migrated)
            let nextVersion = try schemaVersion(migrated)
            guard nextVersion > version else { throw MigrationError.nonAdvancingMigration(from: version, to: nextVersion) }
            guard nextVersion <= currentVersion else { throw MigrationError.unsupportedSchemaVersion(nextVersion) }
            version = nextVersion
        }
        return migrated
    }

    private static func readSchemaVersion(_ data: Data) throws -> Int {
        (try JSONSerialization.jsonObject(with: data) as? [String: Any])?["schemaVersion"] as? Int ?? Workspace.currentSchemaVersion
    }
}

final class AppLifecycleObserver {
    static let defaultNotificationNames = [
        NSApplication.didResignActiveNotification,
        NSApplication.willTerminateNotification,
    ]

    private let center: NotificationCenter
    private let tokens: [NSObjectProtocol]

    init(
        center: NotificationCenter = .default,
        names: [Notification.Name] = Self.defaultNotificationNames,
        onFlush: @escaping () -> Void
    ) {
        self.center = center
        tokens = names.map { name in
            center.addObserver(forName: name, object: nil, queue: nil) { _ in onFlush() }
        }
    }

    deinit {
        tokens.forEach(center.removeObserver)
    }
}
