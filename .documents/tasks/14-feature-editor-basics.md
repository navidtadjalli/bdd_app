# Task 14 - Feature editor basics

## Scope
Implement feature name, description, and tag editing.

## Dependencies
12-navigation-actions-restoration, 13-main-window-ui-tests.

## Assigned model
Codex gpt-5.4

## Rationale
Feature-level editing is the first real authoring workflow the app needs to
support.

## Constraint
Keep the agent/subagent prompt under 200 lines. This limits the prompt handed to
the implementing agent, not the changed code. If the prompt would exceed that,
split the task before assigning it.

## Original plan coverage
- M4-01
- M4-02
- M4-03

## Implementation steps
1. Add editable feature name and multiline description fields.
2. Add feature tags with Enter/comma submission and chip removal.
3. Normalize tags by removing leading `@`, replacing whitespace, and blocking
   exact duplicates.
4. Keep the editing behavior local so later tasks can add background and undo
   without rewriting the fields.

## Acceptance criteria
- AC-1: Feature name and description are editable.
- AC-2: Feature tags accept Enter/comma submission and chip removal.
- AC-3: Tag normalization strips leading `@`, replaces whitespace, and blocks
  exact duplicates.

## Required tests
- T-1: Feature editing tests verify AC-1.
- T-2: Tag-input and normalization tests verify AC-2 and AC-3.

## Verification commands
- `xcodebuild test -project "BDD Studio.xcodeproj" -scheme "BDD Studio" -destination 'platform=macOS' -only-testing:BDDStudioTests/FeatureEditorTests`

## Expected files
- `Sources/BDDStudio/UI/FeatureEditor/*.swift`
- `Tests/BDDStudioTests/FeatureEditorTests.swift`

## Commit message
`feat: add the basic feature editor`

