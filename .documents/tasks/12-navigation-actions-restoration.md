# Task 12 - Navigation actions and restoration

## Scope
Wire feature/scenario create and delete actions, toolbar breadcrumbs, menu
commands, window restoration, and the initial light/dark visual tokens.

## Dependencies
11-main-window-shell.

## Assigned model
Codex gpt-5.4

## Rationale
This is the point where the shell becomes navigable and starts feeling like a
usable editor instead of a mock frame.

## Constraint
Keep the agent/subagent prompt under 200 lines. This limits the prompt handed to
the implementing agent, not the changed code. If the prompt would exceed that,
split the task before assigning it.

## Original plan coverage
- M3-04
- M3-05
- M3-06
- M3-07
- M3-08
- M3-09

## Implementation steps
1. Add feature and scenario creation actions.
2. Keep selection valid after create and delete operations.
3. Add toolbar breadcrumbs and the primary Export action.
4. Add standard menu commands and shortcuts for new feature, new scenario,
   delete, export, settings, undo, and redo.
5. Restore window size and position through native state restoration.
6. Map the design's light and dark visual tokens to the native appearance
   modes.

## Acceptance criteria
- AC-1: Users can create and delete features or scenarios without losing a
  valid selection.
- AC-2: The toolbar exposes breadcrumbs and the primary Export action.
- AC-3: The expected menu commands and shortcuts exist.
- AC-4: Window size and position restore across relaunch.
- AC-5: Light and dark visual tokens map to the native appearance modes.

## Required tests
- T-1: UI tests verify AC-1 and AC-2.
- T-2: Menu and restoration tests verify AC-3 and AC-4.
- T-3: Appearance or snapshot tests verify AC-5.

## Verification commands
- `xcodebuild test -project "BDD Studio.xcodeproj" -scheme "BDD Studio" -destination 'platform=macOS' -only-testing:BDDStudioUITests/MainWindowTests`

## Expected files
- `Sources/BDDStudio/UI/MainWindow/*.swift`
- `Tests/BDDStudioUITests/MainWindowTests.swift`

## Commit message
`feat: wire navigation actions and restoration`

