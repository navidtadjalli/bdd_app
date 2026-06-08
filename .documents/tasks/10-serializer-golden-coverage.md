# Task 10 - Serializer golden coverage

## Scope
Add the golden-file and parser coverage that proves representative workspaces
serialize exactly and remain parseable.

## Dependencies
08-serializer-core, 09-serializer-filenames-validation.

## Assigned model
Claude Haiku

## Rationale
This is a tightly scoped fixture and test-wiring task with established serializer
behavior, which fits Haiku's speed while retaining independent Codex review.

## Constraint
Keep the agent/subagent prompt under 200 lines. This limits the prompt handed to
the implementing agent, not the changed code. If the prompt would exceed that,
split the task before assigning it.

## Original plan coverage
- M7-08
- M7-09
- M7-10

## Implementation steps
1. Add golden tests that cover every supported construct.
2. Add parser validation in CI if the project decides to verify generated files
   with the official Cucumber Gherkin parser.
3. Keep the fixture set small but representative so future changes can be
   reviewed quickly.

## Acceptance criteria
- AC-1: Representative workspaces serialize to exact `.feature` output.
- AC-2: Golden fixtures cover the supported construct set.
- AC-3: Parser validation, if enabled, accepts the generated files in CI.

## Required tests
- T-1: Golden-file tests verify AC-1 and AC-2.
- T-2: CI parser validation, if enabled, verifies AC-3.

## Verification commands
- `xcodebuild test -project "BDD Studio.xcodeproj" -scheme "BDD Studio" -destination 'platform=macOS' -only-testing:BDDStudioTests/GherkinSerializerTests`

## Expected files
- `Tests/BDDStudioTests/GherkinSerializerTests.swift`
- `Tests/BDDStudioTests/Fixtures/Gherkin/*.feature`

## Commit message
`test: add golden coverage for the serializer`
