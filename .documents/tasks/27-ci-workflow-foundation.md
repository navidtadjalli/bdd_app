# Task 27 - CI workflow foundation

## Scope
Add the macOS CI runner, the build-and-test skeleton, and the supported platform
matrix.

## Dependencies
26-quality-lint-security.

## Assigned model
Codex gpt-5.4

## Rationale
The workflow has to exist before the detailed test and policy controls can be
layered on top of it.

## Constraint
Keep the agent/subagent prompt under 200 lines. This limits the prompt handed to
the implementing agent, not the changed code. If the prompt would exceed that,
split the task before assigning it.

## Original plan coverage
- M10-09
- M10-10
- M11-01
- M11-02
- M11-03

## Implementation steps
1. Test clean install, upgrade, corrupted storage, no disk space, read-only
   destination, and non-ASCII content on the supported matrix.
2. Add `.github/workflows/ci.yml` for pushes and pull requests.
3. Pin the macOS runner and select the documented Xcode version.
4. Build with `xcodebuild` using a shared scheme.

## Acceptance criteria
- AC-1: The supported platform matrix is explicitly documented or automated.
- AC-2: CI runs on pushes and pull requests from a pinned macOS runner.
- AC-3: CI builds with the documented Xcode version and shared scheme.

## Required tests
- T-1: Workflow review verifies AC-1 and AC-2.
- T-2: A macOS CI build verifies AC-3.

## Verification commands
- `xcodebuild build -project "BDD Studio.xcodeproj" -scheme "BDD Studio" -destination 'platform=macOS'`

## Expected files
- `.github/workflows/ci.yml`

## Commit message
`ci: add the workflow foundation`

