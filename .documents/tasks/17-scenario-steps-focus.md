# Task 17 - Scenario steps and focus

## Scope
Implement ordered step rows, add/remove/reorder behavior, default rows, and
keyboard focus movement.

## Dependencies
16-scenario-header-type-switch.

## Assigned model
Codex gpt-5.5

## Rationale
This is the main authoring loop for BDD text, so it should be very deliberate
before deletion and validation work lands.

## Constraint
Keep the agent/subagent prompt under 200 lines. This limits the prompt handed to
the implementing agent, not the changed code. If the prompt would exceed that,
split the task before assigning it.

## Original plan coverage
- M5-04
- M5-05
- M5-06
- M5-07
- M5-08
- M5-10

## Implementation steps
1. Render ordered step rows with keyword picker and text field.
2. Add, remove, and reorder steps.
3. Default a new scenario to empty Given/When/Then rows.
4. Default subsequent added steps to `And`.
5. Add optional per-step data tables.
6. Add keyboard focus movement and shortcuts for adding steps.

## Acceptance criteria
- AC-1: Step rows render in a stable order with editable keyword and text.
- AC-2: Users can add, remove, and reorder steps.
- AC-3: A new scenario begins with empty Given/When/Then rows.
- AC-4: Subsequent inserted steps default to `And`.
- AC-5: Per-step data tables can be attached.
- AC-6: Keyboard focus moves safely while adding steps.

## Required tests
- T-1: Step-row tests verify AC-1 through AC-4.
- T-2: Step-table attachment tests verify AC-5.
- T-3: Focus and shortcut tests verify AC-6.

## Verification commands
- `xcodebuild test -project "BDD Studio.xcodeproj" -scheme "BDD Studio" -destination 'platform=macOS' -only-testing:BDDStudioTests/ScenarioEditorTests`

## Expected files
- `Sources/BDDStudio/UI/ScenarioEditor/*.swift`
- `Tests/BDDStudioTests/ScenarioEditorTests.swift`

## Commit message
`feat: add scenario steps and focus handling`

