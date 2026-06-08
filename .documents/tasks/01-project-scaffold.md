# Task 01 - Project scaffold

## Scope
Create the macOS app project, shared test targets, and the initial build wiring
needed for a clean first build.

## Dependencies
None.

## Assigned model
Codex gpt-5.4

## Rationale
This is the buildable shell every later task depends on.

## Constraint
Keep the agent/subagent prompt under 200 lines. This limits the prompt handed to the implementing agent, not the changed code. If the prompt would exceed that, split the task before assigning it.

## Original plan coverage
- M0-01
- M0-02
- M0-03

## Implementation steps
1. Create the Xcode macOS app project and shared unit/UI test targets.
2. Wire the bundle identifier placeholder, deployment target placeholder, and
   version/build-number plumbing.
3. Add a shared scheme that can be discovered by CI and local command line
   builds.
4. Keep the project minimal so the later configuration task can add docs,
   scripts, and assets without reworking the scaffold.

## Acceptance criteria
- AC-1: The app project and shared test targets exist and are discoverable from
  the command line.
- AC-2: Bundle ID, deployment target, version, and build-number plumbing are in
  place.
- AC-3: A clean checkout can build the scaffold without manual project edits.

## Required tests
- T-1: `xcodebuild -list` confirms the project and shared scheme for AC-1.
- T-2: `xcodebuild build` on macOS CI verifies AC-2 and AC-3.

## Verification commands
- `xcodebuild -list -project "BDD Studio.xcodeproj"`
- `xcodebuild build -project "BDD Studio.xcodeproj" -scheme "BDD Studio" -destination 'platform=macOS'`

## Expected files
- `BDD Studio.xcodeproj/project.pbxproj`
- `BDD Studio.xcodeproj/xcshareddata/xcschemes/BDD Studio.xcscheme`

## Commit message
`chore: scaffold the BDD Studio project`

