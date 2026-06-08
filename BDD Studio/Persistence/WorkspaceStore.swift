import Dispatch
import Foundation

struct WorkspaceStore {
    typealias DataWriter = (Data, URL, Data.WritingOptions) throws -> Void

    let fileManager: FileManager
    let baseDirectory: URL
    let encoder: JSONEncoder
    private let writer: DataWriter

    init(
        fileManager: FileManager = .default,
        baseDirectory: URL? = nil,
        encoder: JSONEncoder = JSONEncoder(),
        writer: @escaping DataWriter = { data, url, options in
            try data.write(to: url, options: options)
        }
    ) {
        self.fileManager = fileManager
        self.baseDirectory = baseDirectory
            ?? fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("BDD Studio", isDirectory: true)
        self.encoder = encoder
        self.writer = writer
    }

    var workspaceURL: URL {
        baseDirectory.appendingPathComponent("workspace.json")
    }

    func save(_ workspace: Workspace) throws {
        try fileManager.createDirectory(
            at: baseDirectory,
            withIntermediateDirectories: true,
            attributes: nil
        )
        try writer(encoder.encode(workspace), workspaceURL, .atomic)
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

        pendingTask?.cancel()
        pendingTask = scheduler(delay) { [operation] in
            operation(workspace)
        }
    }

    func cancel() {
        lock.lock()
        defer { lock.unlock() }

        pendingTask?.cancel()
        pendingTask = nil
    }
}
