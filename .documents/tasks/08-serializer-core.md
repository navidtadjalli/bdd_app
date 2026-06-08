# Task 08 - Serializer core

## Scope
Build the pure Gherkin serializer that emits the canonical `.feature` text.

## Dependencies
03-domain-base-models, 04-domain-data-defaults, 07-persistence-recovery-migrations.

## Assigned model
Codex gpt-5.5

## Rationale
Serialization is the main correctness boundary between the editor and exported
files.

## Constraint
Keep the agent/subagent prompt under 200 lines. This limits the prompt handed to
the implementing agent, not the changed code. If the prompt would exceed that,
split the task before assigning it.

## Original plan coverage
- M7-01
- M7-02
- M7-03

## Implementation steps
1. Add a UI-free `GherkinSerializer`.
2. Emit feature tags, `Feature`, descriptions, optional `Background`, scenario
   tags, `Scenario`/`Scenario Outline`, steps, tables, and `Examples`.
3. Make indentation, blank lines, and the final newline deterministic.
4. Keep the serializer isolated from file-system concerns so later filename and
   export tasks can layer on top.

## Acceptance criteria
- AC-1: The serializer can generate representative `.feature` files from the
  domain model.
- AC-2: The output format is deterministic, including indentation and the final
  newline.
- AC-3: The serializer has no UI dependencies.

## Required tests
- T-1: Serializer unit tests verify AC-1 and AC-2.
- T-2: A dependency check or compile-time boundary verifies AC-3.

## Verification commands
- `xcodebuild test -project "BDD Studio.xcodeproj" -scheme "BDD Studio" -destination 'platform=macOS' -only-testing:BDDStudioTests/GherkinSerializerTests`

## Expected files
- `Sources/BDDStudio/Serialization/GherkinSerializer.swift`
- `Tests/BDDStudioTests/GherkinSerializerTests.swift`

## Commit message
`feat: add the core Gherkin serializer`

