# Task 25 - Quality unit and UI coverage

## Scope
Add the unit coverage and UI smoke coverage that protect the core app flow.

## Dependencies
24-accessibility-about.

## Assigned model
Codex gpt-5.4

## Rationale
The app needs strong coverage before the CI and release tasks lock the process
down.

## Constraint
Target <=200 changed implementation lines, excluding tests, fixtures, docs, and
generated Xcode project metadata. If the implementation estimate exceeds that,
split the task before coding.

## Original plan coverage
- M10-01
- M10-02
- M10-03

## Implementation steps
1. Add unit coverage for models, persistence, validation, filenames,
   serialization, tables, and ZIP creation.
2. Add UI smoke tests for first launch, editing, relaunch persistence, export
   preview, and deletion.
3. Run tests in both light and dark appearances where practical.

## Acceptance criteria
- AC-1: The core model, persistence, validation, filename, serialization,
  table, and ZIP paths have unit coverage.
- AC-2: UI smoke tests cover first launch, editing, relaunch persistence,
  export preview, and deletion.
- AC-3: Light and dark appearances are exercised where practical.

## Required tests
- T-1: Unit tests verify AC-1.
- T-2: UI smoke tests verify AC-2.
- T-3: Appearance-aware runs or snapshots verify AC-3.

## Verification commands
- `xcodebuild test -project "BDD Studio.xcodeproj" -scheme "BDD Studio" -destination 'platform=macOS'`

## Expected files
- `Tests/BDDStudioTests/*.swift`
- `Tests/BDDStudioUITests/*.swift`

## Commit message
`test: expand unit and UI coverage`

