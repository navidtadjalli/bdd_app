# Task 28 - CI tests and policy

## Scope
Wire the CI test jobs, result uploads, concurrency cancellation, permissions, and
safe caching policy.

## Dependencies
27-ci-workflow-foundation.

## Assigned model
Codex gpt-5.5

## Rationale
The workflow is only useful if it runs the right tests and fails in the right
ways.

## Constraint
Keep the agent/subagent prompt under 200 lines. This limits the prompt handed to
the implementing agent, not the changed code. If the prompt would exceed that,
split the task before assigning it.

## Original plan coverage
- M11-04
- M11-05
- M11-06
- M11-07
- M11-08
- M11-09

## Implementation steps
1. Run unit and UI tests with result bundles.
2. Upload test results and logs on failure.
3. Run formatting/lint checks if adopted.
4. Cache only safe, reproducible dependency data.
5. Add concurrency cancellation for superseded branch builds.
6. Grant the workflow minimum required GitHub permissions.

## Acceptance criteria
- AC-1: CI runs unit and UI tests with result bundles.
- AC-2: Failures upload useful logs or results.
- AC-3: Optional formatting/lint checks run when adopted.
- AC-4: Caching is limited to safe, reproducible data.
- AC-5: Superseded branch builds cancel cleanly.
- AC-6: Workflow permissions are minimized.

## Required tests
- T-1: CI workflow review or dry run verifies AC-1 and AC-2.
- T-2: CI policy review verifies AC-3 through AC-6.

## Verification commands
- `xcodebuild test -project "BDD Studio.xcodeproj" -scheme "BDD Studio" -destination 'platform=macOS'`

## Expected files
- `.github/workflows/ci.yml`

## Commit message
`ci: add test jobs and policy controls`

