# Task 29 - Release signing prep

## Scope
Prepare the archive script, hardened runtime, entitlements, and signing inputs
needed for the release pipeline.

## Dependencies
28-ci-tests-and-policy, 12-navigation-actions-restoration.

## Assigned model
Codex gpt-5.5

## Rationale
Signing prep should be isolated from notarization so the archive and signing
inputs can be checked independently.

## Constraint
Keep the agent/subagent prompt under 200 lines. This limits the prompt handed to
the implementing agent, not the changed code. If the prompt would exceed that,
split the task before assigning it.

## Original plan coverage
- M12-03
- M12-04
- M12-05
- M12-06
- M12-07

## Implementation steps
1. Configure hardened runtime and the required entitlements.
2. Add `scripts/archive.sh` to create a release archive.
3. Add the GitHub Actions secrets needed for signing and notarization inputs.
4. Export and sign `BDD Studio.app` with hardened runtime.
5. Verify the app with `codesign --verify --deep --strict --verbose=2`.

## Acceptance criteria
- AC-1: Hardened runtime and required entitlements are configured.
- AC-2: The archive script produces a release archive.
- AC-3: The required signing/notary secrets are documented for GitHub Actions.
- AC-4: The signed app passes `codesign --verify --deep --strict --verbose=2`.

## Required tests
- T-1: Archive-script and configuration review verifies AC-1 through AC-3.
- T-2: A macOS signing verification run verifies AC-4.

## Verification commands
- `codesign --verify --deep --strict --verbose=2 "BDD Studio.app"`

## Expected files
- `scripts/archive.sh`
- `.github/workflows/release.yml`
- `entitlements/*.entitlements`

## Commit message
`release: prepare signing inputs and archive script`

