import SwiftUI

/// Navigation actions the focused window publishes for the menu bar and toolbar.
struct WorkspaceActions {
    var newFeature: () -> Void
    var newScenario: () -> Void
    var deleteSelection: () -> Void
    var export: () -> Void
    var canAddScenario: Bool
    var canDelete: Bool
}

struct WorkspaceActionsKey: FocusedValueKey {
    typealias Value = WorkspaceActions
}

extension FocusedValues {
    var workspaceActions: WorkspaceActions? {
        get { self[WorkspaceActionsKey.self] }
        set { self[WorkspaceActionsKey.self] = newValue }
    }
}

/// Standard menu commands and shortcuts. Undo/redo stay the native Edit items.
struct WorkspaceCommands: Commands {
    @FocusedValue(\.workspaceActions) private var actions

    var body: some Commands {
        CommandGroup(replacing: .newItem) {
            Button("New Feature") { actions?.newFeature() }
                .keyboardShortcut("n", modifiers: .command)
                .disabled(actions == nil)
            Button("New Scenario") { actions?.newScenario() }
                .keyboardShortcut("n", modifiers: [.command, .shift])
                .disabled(actions?.canAddScenario != true)
        }
        CommandGroup(replacing: .importExport) {
            Button("Export…") { actions?.export() }
                .keyboardShortcut("e", modifiers: .command)
                .disabled(actions == nil)
        }
        CommandGroup(after: .pasteboard) {
            Button("Delete") { actions?.deleteSelection() }
                .keyboardShortcut(.delete, modifiers: .command)
                .disabled(actions?.canDelete != true)
        }
    }
}
