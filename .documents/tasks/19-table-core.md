# Task 19 - Table core

## Scope
Build the reusable table component that both step tables and Examples will use.

## Dependencies
17-scenario-steps-focus, 18-scenario-delete-tests.

## Assigned model
Codex gpt-5.4

## Rationale
Tables are shared infrastructure, so the basic component should exist before
the editor-specific policies and export escaping land.

## Constraint
Keep the agent/subagent prompt under 200 lines. This limits the prompt handed to
the implementing agent, not the changed code. If the prompt would exceed that,
split the task before assigning it.

## Original plan coverage
- M6-01
- M6-02
- M6-03

## Implementation steps
1. Create a reusable table component for both step tables and Examples.
2. Support adding, deleting, and renaming columns.
3. Support adding and deleting rows while maintaining column alignment.
4. Keep the core component neutral so later tasks can add policy and escaping.

## Acceptance criteria
- AC-1: Step tables and Examples share one reusable table component.
- AC-2: Columns can be added, deleted, and renamed.
- AC-3: Rows can be added and deleted without breaking alignment.

## Required tests
- T-1: Table component tests verify AC-1 and AC-2.
- T-2: Alignment tests verify AC-3.

## Verification commands
- `xcodebuild test -project "BDD Studio.xcodeproj" -scheme "BDD Studio" -destination 'platform=macOS' -only-testing:BDDStudioTests/TableEditorTests`

## Expected files
- `Sources/BDDStudio/UI/Tables/*.swift`
- `Tests/BDDStudioTests/TableEditorTests.swift`

## Commit message
`feat: add the shared table core`

