# Task 11 - Main window shell

## Scope
Build the native macOS window shell, sidebar frame, and initial layout.

## Dependencies
06-persistence-write-path, 07-persistence-recovery-migrations, 10-serializer-golden-coverage.

## Assigned model
Codex gpt-5.5

## Rationale
The app needs a real macOS window before any editor work can feel anchored in
the platform.

## Constraint
Keep the agent/subagent prompt under 200 lines. This limits the prompt handed to
the implementing agent, not the changed code. If the prompt would exceed that,
split the task before assigning it.

## Original plan coverage
- M3-01
- M3-02
- M3-03

## Implementation steps
1. Add the native window with the expected initial size and a practical minimum
   size.
2. Build the 264-point sidebar frame with feature groups and scenario counts.
3. Render selected, hover, truncation, and empty states.
4. Keep the shell thin so selection and editor behavior can layer in later
   tasks.

## Acceptance criteria
- AC-1: The app opens in a native macOS window with the documented initial size
  and a practical minimum size.
- AC-2: The sidebar frame and its empty/selected/hover states render correctly.
- AC-3: Scenario counts and collapsible feature groups appear in the shell.

## Required tests
- T-1: UI smoke tests verify AC-1.
- T-2: Snapshot or UI tests verify AC-2 and AC-3.

## Verification commands
- `xcodebuild test -project "BDD Studio.xcodeproj" -scheme "BDD Studio" -destination 'platform=macOS' -only-testing:BDDStudioUITests/MainWindowTests`

## Expected files
- `Sources/BDDStudio/UI/MainWindow/*.swift`
- `Tests/BDDStudioUITests/MainWindowTests.swift`

## Commit message
`feat: add the main window shell`

