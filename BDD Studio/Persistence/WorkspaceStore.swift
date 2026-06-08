import Dispatch
import Foundation

struct WorkspaceStore {
    struct LoadResult: Equatable {
        struct Diagnostic: Equatable {
            var message: String
            var backupURL: URL
        }

        var workspace: Workspace
        var diagnostic: Diagnostic?
    }

    typealias DataReader = (URL) throws -> Data
    typealias DataWriter = (Data, URL, Data.WritingOptions) throws -> Void
    typealias Backup = (URL, URL) throws -> Void

    let fileManager: FileManager
    let baseDirectory: URL
    let decoder: JSONDecoder
    let encoder: JSONEncoder
    private let emptyWorkspace: () -> Workspace
    private let migrationPlan: WorkspaceMigrationPlan
    private let reader: DataReader
    private let writer: DataWriter
    private let backupURL: (URL) -> URL
    private let backup: Backup

    init(
        fileManager: FileManager = .default,
        baseDirectory: URL? = nil,
        decoder: JSONDecoder = JSONDecoder(),
        encoder: JSONEncoder = JSONEncoder(),
        emptyWorkspace: @escaping () -> Workspace = { Workspace.empty() },
        migrationPlan: WorkspaceMigrationPlan = .init(),
        reader: @escaping DataReader = { try Data(contentsOf: $0) },
        writer: @escaping DataWriter = { data, url, options in
            try data.write(to: url, options: options)
        },
        backupURL: @escaping (URL) -> URL = Self.defaultBackupURL(for:),
        backup: Backup? = nil
    ) {
        self.fileManager = fileManager
        self.baseDirectory = baseDirectory
            ?? fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("BDD Studio", isDirectory: true)
        self.decoder = decoder
        self.encoder = encoder
        self.emptyWorkspace = emptyWorkspace
        self.migrationPlan = migrationPlan
        self.reader = reader
        self.writer = writer
        self.backupURL = backupURL
        self.backup = backup ?? { sourceURL, destinationURL in
            if fileManager.fileExists(atPath: destinationURL.path) {
                try fileManager.removeItem(at: destinationURL)
            }
            try fileManager.createDirectory(
                at: destinationURL.deletingLastPathComponent(),
                withIntermediateDirectories: true,
                attributes: nil
            )
            try fileManager.moveItem(at: sourceURL, to: destinationURL)
        }
    }

    var workspaceURL: URL {
        baseDirectory.appendingPathComponent("workspace.json")
    }

    func load() throws -> LoadResult {
        guard fileManager.fileExists(atPath: workspaceURL.path) else {
            return LoadResult(workspace: emptyWorkspace(), diagnostic: nil)
        }

        let data = try reader(workspaceURL)
        guard !data.isEmpty else { return LoadResult(workspace: emptyWorkspace(), diagnostic: nil) }

        do {
            let migrated = try migrationPlan.migrate(data)
            let workspace = try decoder.decode(Workspace.self, from: migrated).sanitizedForPresentation()
            return LoadResult(workspace: workspace, diagnostic: nil)
        } catch let error as WorkspaceMigrationPlan.MigrationError {
            throw error
        } catch {
            let destinationURL = backupURL(workspaceURL)
            try backup(workspaceURL, destinationURL)
            return LoadResult(
                workspace: emptyWorkspace(),
                diagnostic: .init(message: "Recovered from corrupt workspace data.", backupURL: destinationURL)
            )
        }
    }

    func save(_ workspace: Workspace) throws {
        try fileManager.createDirectory(
            at: baseDirectory,
            withIntermediateDirectories: true,
            attributes: nil
        )
        try writer(encoder.encode(workspace), workspaceURL, .atomic)
    }

    private static func defaultBackupURL(for url: URL) -> URL {
        url.deletingLastPathComponent()
            .appendingPathComponent(url.deletingPathExtension().lastPathComponent + ".corrupt")
            .appendingPathExtension(url.pathExtension)
    }
}

final class ScheduledTask {
    private enum State {
        case pending
        case running
        case finished
        case cancelled
    }

    private let lock = NSLock()
    private let operation: () -> Void
    private let onCancel: () -> Void
    private var state: State = .pending

    init(operation: @escaping () -> Void, onCancel: @escaping () -> Void = {}) {
        self.operation = operation
        self.onCancel = onCancel
    }

    var isCancelled: Bool {
        lock.lock()
        defer { lock.unlock() }
        return state == .cancelled
    }

    func cancel() {
        lock.lock()
        guard state == .pending else {
            lock.unlock()
            return
        }
        state = .cancelled
        lock.unlock()
        onCancel()
    }

    func run() {
        lock.lock()
        guard state == .pending else {
            lock.unlock()
            return
        }
        state = .running
        lock.unlock()

        operation()

        lock.lock()
        state = .finished
        lock.unlock()
    }
}

final class AutosaveCoordinator {
    typealias Scheduler = (_ delay: TimeInterval, _ operation: @escaping () -> Void) -> ScheduledTask

    private let delay: TimeInterval
    private let scheduler: Scheduler
    private let operation: (Workspace) -> Void
    private let lock = NSLock()
    private var pendingTask: ScheduledTask?
    private var pendingWorkspace: Workspace?

    init(
        delay: TimeInterval = 0.5,
        queue: DispatchQueue = .global(qos: .utility),
        operation: @escaping (Workspace) -> Void,
        scheduler: Scheduler? = nil
    ) {
        self.delay = delay
        self.operation = operation
        self.scheduler = scheduler ?? { delay, operation in
            let task = ScheduledTask(operation: operation)
            queue.asyncAfter(deadline: .now() + delay) { [weak task] in
                task?.run()
            }
            return task
        }
    }

    deinit {
        cancel()
    }

    func scheduleSave(for workspace: Workspace) {
        lock.lock()
        defer { lock.unlock() }

        pendingWorkspace = workspace
        pendingTask?.cancel()
        pendingTask = scheduler(delay) { [weak self] in self?.drainPendingSave() }
    }

    func cancel() {
        lock.lock()
        defer { lock.unlock() }

        pendingTask?.cancel()
        pendingTask = nil
        pendingWorkspace = nil
    }

    func flush() {
        guard let workspace = takePendingWorkspace() else { return }
        operation(workspace)
    }

    private func drainPendingSave() {
        guard let workspace = takePendingWorkspace() else { return }
        operation(workspace)
    }

    private func takePendingWorkspace() -> Workspace? {
        lock.lock()
        defer { lock.unlock() }

        pendingTask?.cancel()
        pendingTask = nil
        defer { pendingWorkspace = nil }
        return pendingWorkspace
    }
}
