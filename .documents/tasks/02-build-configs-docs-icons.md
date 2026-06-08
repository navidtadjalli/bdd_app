# Task 02 - Build configs, docs, icons

## Scope
Add Debug/Release settings, the checked-in Xcode version pin or equivalent
documentation, the repository docs and scripts, and the app icon asset slots.

## Dependencies
01-project-scaffold.

## Assigned model
Codex gpt-5.4-mini

## Rationale
Once the project exists, the repository needs stable build metadata and the
instructions that let another machine reproduce it.

## Constraint
Keep the agent/subagent prompt under 200 lines. This limits the prompt handed to
the implementing agent, not the changed code. If the prompt would exceed that,
split the task before assigning it.

## Original plan coverage
- M0-04
- M0-05
- M0-06
- M0-07
- M0-08
- M0-09
- M0-10

## Implementation steps
1. Add Debug and Release configuration values and keep them aligned with the
   documented Xcode baseline.
2. Add a checked-in version pin or a short note that names the required Xcode
   version.
3. Add `README.md`, `LICENSE`, `CHANGELOG.md`, and contribution guidance that
   match the release plan.
4. Add repeatable `scripts/` entry points for build and packaging tasks.
5. Add the app icon asset slots needed for the eventual macOS icon set.

## Acceptance criteria
- AC-1: Build configuration values are checked in and consistent with the
  documented Xcode baseline.
- AC-2: Repository docs and scripts exist for local build, packaging, and
  contribution guidance.
- AC-3: App icon slots are present for the eventual icon set.
- AC-4: A clean checkout still builds after the configuration additions.

## Required tests
- T-1: File-content review or CI check confirms AC-1, AC-2, and AC-3.
- T-2: `xcodebuild build` on macOS CI verifies AC-4.

## Verification commands
- `xcodebuild build -project "BDD Studio.xcodeproj" -scheme "BDD Studio" -destination 'platform=macOS'`

## Expected files
- `README.md`
- `LICENSE`
- `CHANGELOG.md`
- `scripts/build.sh`
- `scripts/package.sh`
- `Assets.xcassets/AppIcon.appiconset/*`

## Commit message
`chore: add build configs and repository docs`

