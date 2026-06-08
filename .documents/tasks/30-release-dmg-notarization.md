# Task 30 - Release DMG and notarization

## Scope
Create, sign, notarize, staple, and validate the DMG, then verify the clean
machine installation path.

## Dependencies
29-release-signing-prep.

## Assigned model
Codex gpt-5.4

## Rationale
This is the shipping gate where the signed app becomes an installable release
artifact.

## Constraint
Keep the agent/subagent prompt under 200 lines. This limits the prompt handed to
the implementing agent, not the changed code. If the prompt would exceed that,
split the task before assigning it.

## Original plan coverage
- M12-08
- M12-09
- M12-10
- M12-11
- M12-12
- M12-13

## Implementation steps
1. Create a polished DMG containing the app and an Applications link.
2. Sign the DMG.
3. Submit the DMG to Apple with `notarytool` and wait for success.
4. Staple the notarization ticket to the app or DMG as appropriate.
5. Validate with `stapler validate` and `spctl --assess`.
6. Run the clean-machine installation test on a supported Mac.
7. Generate a SHA-256 checksum.

## Acceptance criteria
- AC-1: The DMG is polished and contains the app plus an Applications link.
- AC-2: The DMG is signed and notarization succeeds.
- AC-3: The stapled artifact passes `stapler validate` and `spctl --assess`.
- AC-4: The clean-machine install and launch check passes on a supported Mac.
- AC-5: A SHA-256 checksum is generated.

## Required tests
- T-1: Signing/notarization validation verifies AC-1 through AC-3.
- T-2: The manual clean-machine run verifies AC-4.
- T-3: Artifact verification or release automation verifies AC-5.

## Verification commands
- `stapler validate "BDD Studio.dmg"`
- `spctl --assess --type execute --verbose=4 "BDD Studio.app"`

## Expected files
- `BDD Studio.dmg`
- `BDD Studio.sha256`

## Commit message
`release: produce the notarized DMG`

