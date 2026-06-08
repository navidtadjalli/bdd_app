# Task 15 - Feature editor undo and delete

## Scope
Add the optional Background editor, feature deletion, final-feature behavior,
and undo/redo for feature mutations.

## Dependencies
14-feature-editor-basics.

## Assigned model
Codex gpt-5.5

## Rationale
This closes the feature-level workflow so the editor can safely mutate and
recover from changes.

## Constraint
Keep the agent/subagent prompt under 200 lines. This limits the prompt handed to
the implementing agent, not the changed code. If the prompt would exceed that,
split the task before assigning it.

## Original plan coverage
- M4-04
- M4-05
- M4-06
- M4-07
- M4-08

## Implementation steps
1. Build the optional Background step editor.
2. Add a feature delete action with a confirmation alert.
3. Define the behavior for deleting the final feature.
4. Wire undo/redo support for feature-level mutations.
5. Keep the delete and undo flows compatible with persistence and later export
   tasks.

## Acceptance criteria
- AC-1: The Background editor can be shown and edited.
- AC-2: Feature deletion always asks for confirmation.
- AC-3: Final-feature deletion follows the documented behavior.
- AC-4: Undo/redo works for feature-level mutations.

## Required tests
- T-1: Background-editor tests verify AC-1.
- T-2: Delete-confirmation tests verify AC-2 and AC-3.
- T-3: Undo/redo tests verify AC-4.

## Verification commands
- `xcodebuild test -project "BDD Studio.xcodeproj" -scheme "BDD Studio" -destination 'platform=macOS' -only-testing:BDDStudioTests/FeatureEditorTests`

## Expected files
- `Sources/BDDStudio/UI/FeatureEditor/*.swift`
- `Tests/BDDStudioTests/FeatureEditorTests.swift`

## Commit message
`feat: add feature undo and delete handling`

