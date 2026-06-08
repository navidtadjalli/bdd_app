# Task 20 - Table policies and validation

## Scope
Add the discoverable table controls, keyboard navigation, validation rules, and
export escaping behavior.

## Dependencies
19-table-core.

## Assigned model
Codex gpt-5.5

## Rationale
The table component becomes safe only when its user-facing controls and data
rules are explicit.

## Constraint
Keep the agent/subagent prompt under 200 lines. This limits the prompt handed to
the implementing agent, not the changed code. If the prompt would exceed that,
split the task before assigning it.

## Original plan coverage
- M6-04
- M6-05
- M6-06
- M6-07
- M6-08
- M6-09
- M6-10

## Implementation steps
1. Prevent deletion of the final column, or present a clear empty-table state.
2. Replace the hidden double-click delete gesture with a discoverable control.
3. Add keyboard navigation between cells.
4. Validate duplicate or empty example headers.
5. Validate that `<placeholders>` in outline steps match Examples columns and
   report unused columns.
6. Escape table values correctly when exporting `|`, `\`, and newlines.

## Acceptance criteria
- AC-1: The final-column policy is explicit.
- AC-2: Column deletion is discoverable.
- AC-3: Keyboard navigation works between cells.
- AC-4: Duplicate or empty Example headers are rejected or flagged as
  documented.
- AC-5: Placeholder mismatches and unused columns are reported.
- AC-6: Exported table values escape `|`, `\`, and newlines correctly.

## Required tests
- T-1: Table policy tests verify AC-1, AC-2, and AC-3.
- T-2: Validation tests verify AC-4 and AC-5.
- T-3: Escaping tests verify AC-6.

## Verification commands
- `xcodebuild test -project "BDD Studio.xcodeproj" -scheme "BDD Studio" -destination 'platform=macOS' -only-testing:BDDStudioTests/TableEditorTests`

## Expected files
- `Sources/BDDStudio/UI/Tables/*.swift`
- `Sources/BDDStudio/Domain/Table.swift`
- `Tests/BDDStudioTests/TableEditorTests.swift`

## Commit message
`feat: add table policies and validation`

