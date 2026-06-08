# Task 05 - Domain edge cases and tests

## Scope
Lock down the domain policies for empty rows, empty columns, and equality
behavior.

## Dependencies
03-domain-base-models, 04-domain-data-defaults.

## Assigned model
Codex gpt-5.4-mini

## Rationale
These policy choices are small, but they prevent the rest of the model from
drifting into ambiguous behavior later.

## Constraint
Keep the agent/subagent prompt under 200 lines. This limits the prompt handed to
the implementing agent, not the changed code. If the prompt would exceed that,
split the task before assigning it.

## Original plan coverage
- M1-08
- M1-09

## Implementation steps
1. Decide whether empty rows and columns are preserved or removed, and encode
   that decision in the domain helpers.
2. Add tests for equality, IDs, and round-trip behavior around those edge
   cases.
3. Make the policy explicit enough that later table tasks can follow it without
   re-deciding the rule.

## Acceptance criteria
- AC-1: The empty-row and empty-column policy is explicitly encoded in the
  domain behavior.
- AC-2: Equality and ID behavior remain stable through encode/decode cycles.
- AC-3: The policy is backed by automated tests.

## Required tests
- T-1: Edge-case domain tests verify AC-1 and AC-2.
- T-2: The same test file or fixture set verifies AC-3.

## Verification commands
- `xcodebuild test -project "BDD Studio.xcodeproj" -scheme "BDD Studio" -destination 'platform=macOS' -only-testing:BDDStudioTests/DomainModelTests`

## Expected files
- `Tests/BDDStudioTests/DomainModelTests.swift`
- `Tests/BDDStudioTests/Fixtures/Domain/*.json`

## Commit message
`test: lock down domain edge-case policy`
