# Task 16 - Scenario header and type switch

## Scope
Implement scenario name, tags, and the Scenario/Scenario Outline type switch.

## Dependencies
14-feature-editor-basics, 15-feature-editor-undo-delete.

## Assigned model
Codex gpt-5.4

## Rationale
Scenario identity is the top of the step workflow, so it needs to be settled
before row editing can land.

## Constraint
Keep the agent/subagent prompt under 200 lines. This limits the prompt handed to
the implementing agent, not the changed code. If the prompt would exceed that,
split the task before assigning it.

## Original plan coverage
- M5-01
- M5-02
- M5-03

## Implementation steps
1. Add editable scenario name and tags.
2. Add the Scenario/Scenario Outline segmented control.
3. Preserve examples when temporarily switching an outline to a normal
   scenario, unless later product decisions explicitly say otherwise.

## Acceptance criteria
- AC-1: Scenario name and tags are editable.
- AC-2: The Scenario/Scenario Outline control switches the scenario type.
- AC-3: Temporarily switching an outline to a scenario preserves examples.

## Required tests
- T-1: Scenario header tests verify AC-1 and AC-2.
- T-2: Type-switch tests verify AC-3.

## Verification commands
- `xcodebuild test -project "BDD Studio.xcodeproj" -scheme "BDD Studio" -destination 'platform=macOS' -only-testing:BDDStudioTests/ScenarioEditorTests`

## Expected files
- `Sources/BDDStudio/UI/ScenarioEditor/*.swift`
- `Tests/BDDStudioTests/ScenarioEditorTests.swift`

## Commit message
`feat: add the scenario header and type switch`

