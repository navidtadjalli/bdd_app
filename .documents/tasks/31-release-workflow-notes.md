# Task 31 - Release workflow notes

## Scope
Add the tag-triggered release workflow, upload steps, manual dispatch, and
release troubleshooting notes.

## Dependencies
30-release-dmg-notarization.

## Assigned model
Codex gpt-5.4-mini

## Rationale
The release pipeline still needs the final publishing and documentation pieces
to be usable by the release owner.

## Constraint
Keep the agent/subagent prompt under 200 lines. This limits the prompt handed to
the implementing agent, not the changed code. If the prompt would exceed that,
split the task before assigning it.

## Original plan coverage
- M12-14
- M12-15
- M12-16
- M12-17
- M12-18

## Implementation steps
1. Trigger the release workflow from semantic version tags such as `v1.0.0`.
2. Upload the DMG, checksum, and release notes to GitHub Releases.
3. Keep signing secrets unavailable to pull-request workflows and forked code.
4. Add a manual workflow dispatch for release-candidate builds.
5. Document certificate rotation and notarization troubleshooting.

## Acceptance criteria
- AC-1: Tag pushes trigger the release workflow.
- AC-2: The DMG, checksum, and release notes upload to GitHub Releases.
- AC-3: Signing secrets stay unavailable to pull-request workflows and forks.
- AC-4: A manual release-candidate dispatch exists.
- AC-5: Certificate-rotation and notarization troubleshooting are documented.

## Required tests
- T-1: Workflow review or dry run verifies AC-1 through AC-4.
- T-2: Documentation review verifies AC-5.

## Verification commands
- `xcodebuild` is not required here; verify the workflow by tag-triggered CI on macOS.

## Expected files
- `.github/workflows/release.yml`
- `docs/release-notes.md`
- `docs/notarization.md`

## Commit message
`release: add the release workflow and notes`

