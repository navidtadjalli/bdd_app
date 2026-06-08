# Task 04 - Domain data defaults

## Scope
Fill in the feature, scenario, and nested data payload behavior that the editor
and serializer expect.

## Dependencies
03-domain-base-models.

## Assigned model
Codex gpt-5.4

## Rationale
The editor needs predictable defaults and deterministic ordering before any
mutation or persistence work can feel stable.

## Constraint
Keep the agent/subagent prompt under 200 lines. This limits the prompt handed to
the implementing agent, not the changed code. If the prompt would exceed that,
split the task before assigning it.

## Original plan coverage
- M1-04
- M1-05
- M1-06
- M1-07

## Implementation steps
1. Add support for feature tags, scenario tags, descriptions, backgrounds, step
   tables, and examples tables.
2. Make ordering deterministic so repeated encode/decode cycles do not reshuffle
   user-visible data.
3. Add a schema version field for persisted workspace data.
4. Define default objects for a new feature and a new scenario.

## Acceptance criteria
- AC-1: Feature and scenario data can represent tags, descriptions, background
  steps, step tables, and Examples tables.
- AC-2: Round-tripping the domain preserves ordering deterministically.
- AC-3: New feature and scenario defaults match the documented editor start
  state.
- AC-4: Persisted workspace data includes a schema version.

## Required tests
- T-1: Encode/decode tests verify AC-1, AC-2, and AC-4.
- T-2: Default-object tests verify AC-3.

## Verification commands
- `xcodebuild test -project "BDD Studio.xcodeproj" -scheme "BDD Studio" -destination 'platform=macOS' -only-testing:BDDStudioTests/DomainModelTests`

## Expected files
- `Sources/BDDStudio/Domain/*.swift`
- `Tests/BDDStudioTests/DomainModelTests.swift`

## Commit message
`feat: flesh out the BDD domain data defaults`

