# Task 18 - Scenario delete tests

## Scope
Add scenario deletion with confirmation and predictable selection behavior, and
lock it down with focused tests.

## Dependencies
17-scenario-steps-focus.

## Assigned model
Codex gpt-5.4-mini

## Rationale
Deletion behavior is easier to trust once the row editor is already stable and
focus-safe.

## Constraint
Keep the agent/subagent prompt under 200 lines. This limits the prompt handed to
the implementing agent, not the changed code. If the prompt would exceed that,
split the task before assigning it.

## Original plan coverage
- M5-09
- M5-11

## Implementation steps
1. Add scenario deletion with confirmation.
2. Keep selection predictable after deletion.
3. Add tests that exercise deletion, ordering, and focus-safe mutations.

## Acceptance criteria
- AC-1: Scenario deletion always asks for confirmation.
- AC-2: Selection remains predictable after scenario deletion.
- AC-3: Deletion and focus-safe mutations are covered by automated tests.

## Required tests
- T-1: Delete-confirmation tests verify AC-1.
- T-2: Selection tests verify AC-2.
- T-3: Mutation and focus-safety tests verify AC-3.

## Verification commands
- `xcodebuild test -project "BDD Studio.xcodeproj" -scheme "BDD Studio" -destination 'platform=macOS' -only-testing:BDDStudioTests/ScenarioEditorTests`

## Expected files
- `Sources/BDDStudio/UI/ScenarioEditor/*.swift`
- `Tests/BDDStudioTests/ScenarioEditorTests.swift`

## Commit message
`test: cover scenario deletion and focus safety`

