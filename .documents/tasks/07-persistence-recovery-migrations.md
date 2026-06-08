# Task 07 - Persistence recovery and migrations

## Scope
Handle app launch recovery, corrupt-data backups, migration dispatch, and
selection safety.

## Dependencies
06-persistence-write-path.

## Assigned model
Codex gpt-5.4

## Rationale
The write path is only useful if the app can reopen safely after a bad file or a
schema change.

## Constraint
Keep the agent/subagent prompt under 200 lines. This limits the prompt handed to
the implementing agent, not the changed code. If the prompt would exceed that,
split the task before assigning it.

## Original plan coverage
- M2-04
- M2-05
- M2-06
- M2-07
- M2-08
- M2-09

## Implementation steps
1. Flush pending saves when the app resigns active or terminates.
2. Recover gracefully from missing, empty, or corrupt workspace files.
3. Preserve the corrupt file as a backup before resetting data.
4. Add migration infrastructure keyed by schema version.
5. Ensure stale selection or expansion state never prevents the workspace from
   opening.

## Acceptance criteria
- AC-1: Pending edits are flushed when the app resigns active or terminates.
- AC-2: Missing, empty, and corrupt files recover without crashing.
- AC-3: Corrupt input is backed up before the workspace resets.
- AC-4: Schema-versioned migrations run before the workspace is presented.
- AC-5: Stale selection does not block workspace open.

## Required tests
- T-1: Lifecycle flush tests verify AC-1.
- T-2: Recovery and backup tests verify AC-2 and AC-3.
- T-3: Migration tests verify AC-4 and AC-5.

## Verification commands
- `xcodebuild test -project "BDD Studio.xcodeproj" -scheme "BDD Studio" -destination 'platform=macOS' -only-testing:BDDStudioTests/PersistenceTests`

## Expected files
- `Sources/BDDStudio/Persistence/WorkspaceStore.swift`
- `Sources/BDDStudio/Persistence/WorkspaceMigration.swift`
- `Tests/BDDStudioTests/PersistenceTests.swift`

## Commit message
`feat: harden persistence recovery and migrations`

