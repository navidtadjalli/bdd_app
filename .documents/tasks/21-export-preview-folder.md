# Task 21 - Export preview and folder export

## Scope
Recreate the export sheet with the filename list, syntax preview, and folder
export path.

## Dependencies
20-table-policies-validation, 08-serializer-core, 09-serializer-filenames-validation, 10-serializer-golden-coverage.

## Assigned model
Codex gpt-5.4

## Rationale
The export path should be readable and previewable before ZIP, copy-all, and
conflict policy work build on it.

## Constraint
Keep the agent/subagent prompt under 200 lines. This limits the prompt handed to
the implementing agent, not the changed code. If the prompt would exceed that,
split the task before assigning it.

## Original plan coverage
- M8-01
- M8-02
- M8-06
- M8-07
- M8-08

## Implementation steps
1. Recreate the export sheet with the generated filename list and syntax
   preview.
2. Add export-all to a user-selected folder through the appropriate macOS file
   panel.
3. Surface write, permission, and disk errors in actionable alerts.
4. Show a native success confirmation and reveal the exported result in Finder.
5. Keep the preview in sync with the serializer output.

## Acceptance criteria
- AC-1: The export sheet shows the generated filename list and syntax preview.
- AC-2: Folder export works through the standard macOS file picker.
- AC-3: Write, permission, and disk errors are surfaced in actionable alerts.
- AC-4: Successful exports show a native confirmation and reveal the result in
  Finder.

## Required tests
- T-1: Preview/content-parity tests verify AC-1.
- T-2: Folder-export tests verify AC-2.
- T-3: Failure-handling tests verify AC-3 and AC-4.

## Verification commands
- `xcodebuild test -project "BDD Studio.xcodeproj" -scheme "BDD Studio" -destination 'platform=macOS' -only-testing:BDDStudioTests/ExportTests`

## Expected files
- `Sources/BDDStudio/UI/Export/*.swift`
- `Sources/BDDStudio/Export/*.swift`
- `Tests/BDDStudioTests/ExportTests.swift`

## Commit message
`feat: add export preview and folder export`

