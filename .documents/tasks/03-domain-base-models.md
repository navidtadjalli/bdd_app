# Task 03 - Domain base models

## Scope
Define the core domain types and enums that every later feature uses.

## Dependencies
01-project-scaffold, 02-build-configs-docs-icons.

## Assigned model
Codex gpt-5.4

## Rationale
The serializer, persistence layer, and editors all need one canonical domain
shape before they can move safely.

## Constraint
Keep the agent/subagent prompt under 200 lines. This limits the prompt handed to
the implementing agent, not the changed code. If the prompt would exceed that,
split the task before assigning it.

## Original plan coverage
- M1-01
- M1-02
- M1-03

## Implementation steps
1. Add Codable value types for workspace, feature, scenario, step, table, and
   preferences.
2. Model scenario kinds as `scenario` and `scenarioOutline`.
3. Model step keywords as `Given`, `When`, `Then`, `And`, and `But`.
4. Keep the model free of UI dependencies so later tasks can reuse it in tests
   and serialization.

## Acceptance criteria
- AC-1: The core workspace, feature, scenario, step, table, and preferences
  types exist as Codable value types.
- AC-2: Scenario kinds and step keywords match the documented set exactly.
- AC-3: The model layer has no UI dependencies.

## Required tests
- T-1: Codable round-trip tests verify AC-1 and AC-2.
- T-2: A compilation-level dependency check verifies AC-3.

## Verification commands
- `xcodebuild test -project "BDD Studio.xcodeproj" -scheme "BDD Studio" -destination 'platform=macOS' -only-testing:BDDStudioTests/DomainModelTests`

## Expected files
- `Sources/BDDStudio/Domain/*.swift`
- `Tests/BDDStudioTests/DomainModelTests.swift`

## Commit message
`feat: add the core BDD domain models`

