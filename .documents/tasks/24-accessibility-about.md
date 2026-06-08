# Task 24 - Accessibility and About

## Scope
Add accessibility support, destructive confirmations, and the app information
surface.

## Dependencies
23-settings-appearance-density.

## Assigned model
Codex gpt-5.4-mini

## Rationale
Accessibility and app metadata are the final day-to-day polish items before CI
and release hardening take over.

## Constraint
Keep the agent/subagent prompt under 200 lines. This limits the prompt handed to
the implementing agent, not the changed code. If the prompt would exceed that,
split the task before assigning it.

## Original plan coverage
- M9-06
- M9-07
- M9-08
- M9-09
- M9-10
- M9-11

## Implementation steps
1. Add accessibility labels, values, hints, focus order, and sufficient hit
   targets.
2. Verify keyboard-only operation and VoiceOver navigation.
3. Verify contrast in all supported appearances and respect Reduce Motion and
   Increase Contrast where applicable.
4. Add confirmation dialogs for destructive feature/scenario deletion.
5. Add About, version, support, and license information.

## Acceptance criteria
- AC-1: The core authoring and export surfaces are accessible by keyboard and
  VoiceOver.
- AC-2: Contrast and motion settings remain usable in the supported
  appearances.
- AC-3: Destructive actions confirm before they destroy data.
- AC-4: About/version/support/license information is available in-app.

## Required tests
- T-1: Accessibility-focused UI checks verify AC-1 and AC-2.
- T-2: Delete-confirmation tests verify AC-3.
- T-3: About-panel or settings tests verify AC-4.

## Verification commands
- `xcodebuild test -project "BDD Studio.xcodeproj" -scheme "BDD Studio" -destination 'platform=macOS' -only-testing:BDDStudioTests/SettingsTests`

## Expected files
- `Sources/BDDStudio/UI/Settings/*.swift`
- `Sources/BDDStudio/UI/About/*.swift`
- `Tests/BDDStudioTests/SettingsTests.swift`

## Commit message
`feat: add accessibility polish and app info`

