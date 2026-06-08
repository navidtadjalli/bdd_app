# Task 06 - Persistence write path

## Scope
Create the Application Support store, the atomic write path, and the autosave
mechanism.

## Dependencies
03-domain-base-models, 04-domain-data-defaults, 05-domain-edge-cases-tests.

## Assigned model
Codex gpt-5.4

## Rationale
Persistence is the first place where user edits can be lost, so the write path
needs to be narrow and explicit.

## Constraint
Keep the agent/subagent prompt under 200 lines. This limits the prompt handed to
the implementing agent, not the changed code. If the prompt would exceed that,
split the task before assigning it.

## Original plan coverage
- M2-01
- M2-02
- M2-03

## Implementation steps
1. Store the workspace under `~/Library/Application Support/BDD Studio/`.
2. Write changes atomically through a temporary file and replacement strategy.
3. Debounce autosave so keystroke-level editing does not create constant disk
   churn.
4. Keep the write path isolated from UI code so it can be unit tested directly.

## Acceptance criteria
- AC-1: The workspace store resolves to the documented Application Support
  location.
- AC-2: Saves use an atomic replacement strategy.
- AC-3: Autosave is debounced rather than firing on every edit event.

## Required tests
- T-1: Store-path and atomic-write tests verify AC-1 and AC-2.
- T-2: Autosave timing tests verify AC-3.

## Verification commands
- `xcodebuild test -project "BDD Studio.xcodeproj" -scheme "BDD Studio" -destination 'platform=macOS' -only-testing:BDDStudioTests/PersistenceTests`

## Expected files
- `Sources/BDDStudio/Persistence/WorkspaceStore.swift`
- `Tests/BDDStudioTests/PersistenceTests.swift`

## Commit message
`feat: add the workspace write path`

