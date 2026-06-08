# Task 23 - Settings appearance and density

## Scope
Add the standard Settings scene, appearance controls, and density controls.

## Dependencies
21-export-preview-folder, 22-export-zip-copy-single.

## Assigned model
Codex gpt-5.4

## Rationale
The product should look and behave like a macOS app, not a prototype with a
floating tweak panel.

## Constraint
Keep the agent/subagent prompt under 200 lines. This limits the prompt handed to
the implementing agent, not the changed code. If the prompt would exceed that,
split the task before assigning it.

## Original plan coverage
- M9-01
- M9-02
- M9-03
- M9-04
- M9-05

## Implementation steps
1. Add a standard Settings scene.
2. Support System/Light/Dark appearance and map the design's light and dark
   palettes to those modes.
3. Support comfortable and compact density.
4. Decide whether accent and font selection ship in v1; if not, document the
   omission.
5. Use system fonts by default and avoid runtime web-font dependencies.

## Acceptance criteria
- AC-1: A standard Settings scene exists.
- AC-2: System/Light/Dark appearance works and maps to the intended palettes.
- AC-3: Comfortable and compact density are available.
- AC-4: Accent and font selection are either documented as omitted or shipped
  intentionally.
- AC-5: System fonts remain the default and there are no runtime web-font
  dependencies.

## Required tests
- T-1: Settings persistence or UI tests verify AC-1 through AC-3.
- T-2: Documentation review or configuration tests verify AC-4 and AC-5.

## Verification commands
- `xcodebuild test -project "BDD Studio.xcodeproj" -scheme "BDD Studio" -destination 'platform=macOS' -only-testing:BDDStudioTests/SettingsTests`

## Expected files
- `Sources/BDDStudio/UI/Settings/*.swift`
- `Tests/BDDStudioTests/SettingsTests.swift`

## Commit message
`feat: add settings appearance and density controls`

