# Task 22 - Export ZIP, copy-all, and single-feature

## Scope
Add ZIP export, copy-all, single-feature export, and the no-silent-overwrite
policy.

## Dependencies
21-export-preview-folder.

## Assigned model
Codex gpt-5.4-mini

## Rationale
These are the alternate export paths that round out the user-visible workflow.

## Constraint
Keep the agent/subagent prompt under 200 lines. This limits the prompt handed to
the implementing agent, not the changed code. If the prompt would exceed that,
split the task before assigning it.

## Original plan coverage
- M8-03
- M8-04
- M8-05
- M8-09

## Implementation steps
1. Add ZIP export containing one `.feature` file per feature.
2. Add single-feature export from the feature context menu.
3. Add Copy All using the macOS pasteboard.
4. Never overwrite existing files without confirmation or a documented conflict
   policy.
5. Cover filenames, duplicate names, ZIP contents, and failures with tests.

## Acceptance criteria
- AC-1: ZIP export contains one `.feature` per feature.
- AC-2: Single-feature export works from the feature context menu.
- AC-3: Copy All writes the expected text to the pasteboard.
- AC-4: Existing files are not overwritten silently.

## Required tests
- T-1: ZIP-content tests verify AC-1.
- T-2: Single-export and copy-all tests verify AC-2 and AC-3.
- T-3: Conflict-policy tests verify AC-4.

## Verification commands
- `xcodebuild test -project "BDD Studio.xcodeproj" -scheme "BDD Studio" -destination 'platform=macOS' -only-testing:BDDStudioTests/ExportTests`

## Expected files
- `Sources/BDDStudio/UI/Export/*.swift`
- `Sources/BDDStudio/Export/*.swift`
- `Tests/BDDStudioTests/ExportTests.swift`

## Commit message
`feat: add ZIP, copy-all, and single-feature export`

