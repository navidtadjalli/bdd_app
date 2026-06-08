# Task 13 - Main window UI tests

## Scope
Add UI smoke tests for sidebar navigation, empty workspace behavior, and the
basic create/select/delete flow.

## Dependencies
11-main-window-shell, 12-navigation-actions-restoration.

## Assigned model
Codex gpt-5.4-mini

## Rationale
The shell needs a small test loop before the deeper editors start relying on
its selection and navigation behavior.

## Constraint
Keep the agent/subagent prompt under 200 lines. This limits the prompt handed to
the implementing agent, not the changed code. If the prompt would exceed that,
split the task before assigning it.

## Original plan coverage
- M3-10

## Implementation steps
1. Add a UI smoke test for the empty workspace.
2. Add a UI smoke test for navigating between features and scenarios.
3. Add a smoke path that proves selection stays valid after create/delete
   mutations.

## Acceptance criteria
- AC-1: The empty workspace is navigable in a UI test.
- AC-2: Sidebar navigation across features and scenarios works in a UI test.
- AC-3: Create/delete mutations keep selection valid in a UI test.

## Required tests
- T-1: Empty-state smoke test verifies AC-1.
- T-2: Navigation smoke test verifies AC-2.
- T-3: Mutation smoke test verifies AC-3.

## Verification commands
- `xcodebuild test -project "BDD Studio.xcodeproj" -scheme "BDD Studio" -destination 'platform=macOS' -only-testing:BDDStudioUITests/MainWindowTests`

## Expected files
- `Tests/BDDStudioUITests/MainWindowTests.swift`

## Commit message
`test: cover main-window navigation with UI smoke tests`

