# Task 09 - Serializer filenames and validation

## Scope
Add safe slugging, duplicate-name handling, and validation severities for the
serializer/export pipeline.

## Dependencies
08-serializer-core.

## Assigned model
Codex gpt-5.4-mini

## Rationale
The serializer needs a file-system policy before the export layer can trust its
output.

## Constraint
Keep the agent/subagent prompt under 200 lines. This limits the prompt handed to
the implementing agent, not the changed code. If the prompt would exceed that,
split the task before assigning it.

## Original plan coverage
- M7-04
- M7-05
- M7-06
- M7-07

## Implementation steps
1. Generate filesystem-safe lowercase filenames.
2. Resolve duplicate slugs deterministically, such as `login.feature` and
   `login_2.feature`.
3. Prevent path traversal and invalid filename characters.
4. Define blocking error, warning, and info validation levels for empty names,
   empty step text, outline/example mismatches, duplicate headers, and outlines
   without usable examples.

## Acceptance criteria
- AC-1: Filename generation is safe and deterministic.
- AC-2: Duplicate names resolve predictably.
- AC-3: Invalid path characters and traversal attempts are blocked.
- AC-4: Validation severities match the documented rules.

## Required tests
- T-1: Filename slug tests verify AC-1, AC-2, and AC-3.
- T-2: Validation tests verify AC-4.

## Verification commands
- `xcodebuild test -project "BDD Studio.xcodeproj" -scheme "BDD Studio" -destination 'platform=macOS' -only-testing:BDDStudioTests/GherkinSerializerTests`

## Expected files
- `Sources/BDDStudio/Serialization/GherkinSerializer.swift`
- `Sources/BDDStudio/Validation/ValidationIssue.swift`
- `Tests/BDDStudioTests/GherkinSerializerTests.swift`

## Commit message
`feat: add filename safety and validation rules`

