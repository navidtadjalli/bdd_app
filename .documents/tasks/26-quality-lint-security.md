# Task 26 - Quality lint and security

## Scope
Add the warning policy, optional formatting/lint checks, and the no-network,
sandboxed, privacy-documented baseline.

## Dependencies
25-quality-unit-ui-coverage.

## Assigned model
Codex gpt-5.4-mini

## Rationale
This keeps the codebase honest about warnings, tool adoption, and the app's
privacy posture.

## Constraint
Keep the agent/subagent prompt under 200 lines. This limits the prompt handed to
the implementing agent, not the changed code. If the prompt would exceed that,
split the task before assigning it.

## Original plan coverage
- M10-04
- M10-05
- M10-06
- M10-07
- M10-08

## Implementation steps
1. Add SwiftLint/SwiftFormat only if the configuration is checked in and
   enforced consistently.
2. Enable strict compiler warnings and treat new warnings as failures.
3. Confirm the app requires no network access or analytics for v1.
4. Use sandbox entitlements and user-selected file access only.
5. Document the local data location and privacy behavior.

## Acceptance criteria
- AC-1: Tooling is either absent or checked in and enforced consistently.
- AC-2: New compiler warnings fail the build.
- AC-3: The app does not require network access or analytics in v1.
- AC-4: Sandbox entitlements and user-selected file access are the only file
  access modes used.
- AC-5: Local data location and privacy behavior are documented.

## Required tests
- T-1: Build-policy checks verify AC-1 and AC-2.
- T-2: Security/privacy review verifies AC-3, AC-4, and AC-5.

## Verification commands
- `xcodebuild build -project "BDD Studio.xcodeproj" -scheme "BDD Studio" -destination 'platform=macOS'`

## Expected files
- `docs/privacy.md`
- `README.md`
- `swiftlint.yml` or `swiftformat` config if adopted

## Commit message
`chore: tighten warnings and security baseline`

