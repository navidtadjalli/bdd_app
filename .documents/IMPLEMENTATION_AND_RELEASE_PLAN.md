# BDD Studio - Execution Index

This file condenses the original plan into a dependency-ordered execution map.
The detailed work now lives in `.documents/tasks/`, and the original scope,
release path, and out-of-scope decisions remain intact.

Current completion status is tracked in `.documents/TASK_STATUS.md`.

## Manual Gates

These are owner or Mac-side prerequisites, not agent-completable code tasks.
All executable tasks below use Codex model assignments only.

- M11-10: default-branch protection with required CI checks.
- M12-01: Apple Developer Program enrollment.
- M12-02: Developer ID Application certificate availability and export.
- M12-12: clean-machine install and launch verification on a supported Mac;
  task 30 revisits this as a manual verification gate.

## Task Index

1. `.documents/tasks/01-project-scaffold.md` - App project shell, targets, and
   initial build wiring.
2. `.documents/tasks/02-build-configs-docs-icons.md` - Build settings, docs,
   scripts, version pinning, and icon assets.
3. `.documents/tasks/03-domain-base-models.md` - Core domain types and enums.
4. `.documents/tasks/04-domain-data-defaults.md` - Feature/scenario payloads,
   defaults, and deterministic ordering.
5. `.documents/tasks/05-domain-edge-cases-tests.md` - Empty-row policy and
   domain round-trip tests.
6. `.documents/tasks/06-persistence-write-path.md` - Application Support store,
   atomic writes, and autosave.
7. `.documents/tasks/07-persistence-recovery-migrations.md` - Recovery,
   corruption handling, and migrations.
8. `.documents/tasks/08-serializer-core.md` - Pure Gherkin emission and
   formatting rules.
9. `.documents/tasks/09-serializer-filenames-validation.md` - Slugs, filename
   safety, and validation severities.
10. `.documents/tasks/10-serializer-golden-coverage.md` - Golden-file and parser
    coverage.
11. `.documents/tasks/11-main-window-shell.md` - Window chrome, sidebar shell,
    and initial layout.
12. `.documents/tasks/12-navigation-actions-restoration.md` - Create/delete
    navigation, menus, shortcuts, restoration, and appearance tokens.
13. `.documents/tasks/13-main-window-ui-tests.md` - Sidebar navigation smoke
    tests and empty-state behavior.
14. `.documents/tasks/14-feature-editor-basics.md` - Feature name, description,
    and tags.
15. `.documents/tasks/15-feature-editor-undo-delete.md` - Background, delete
    flow, final-feature policy, and undo/redo.
16. `.documents/tasks/16-scenario-header-type-switch.md` - Scenario identity,
    tags, and type switching.
17. `.documents/tasks/17-scenario-steps-focus.md` - Step rows, ordering, and
    keyboard focus.
18. `.documents/tasks/18-scenario-delete-tests.md` - Scenario deletion and
    focus-safe mutation tests.
19. `.documents/tasks/19-table-core.md` - Shared table component basics.
20. `.documents/tasks/20-table-policies-validation.md` - Table controls,
    keyboard navigation, validation, and escaping.
21. `.documents/tasks/21-export-preview-folder.md` - Export sheet, preview, and
    folder export.
22. `.documents/tasks/22-export-zip-copy-single.md` - ZIP, copy-all, single
    feature export, and conflict policy.
23. `.documents/tasks/23-settings-appearance-density.md` - Settings scene and
    appearance/density controls.
24. `.documents/tasks/24-accessibility-about.md` - Accessibility, destructive
    confirmation, and About/support metadata.
25. `.documents/tasks/25-quality-unit-ui-coverage.md` - Unit coverage and UI
    smoke coverage.
26. `.documents/tasks/26-quality-lint-security.md` - Linting, warnings,
    sandboxing, privacy, and network-free policy.
27. `.documents/tasks/27-ci-workflow-foundation.md` - CI runner, build,
    platform matrix, and workflow skeleton.
28. `.documents/tasks/28-ci-tests-and-policy.md` - CI test jobs, uploads,
    concurrency, and permissions.
29. `.documents/tasks/29-release-signing-prep.md` - Archive setup, hardened
    runtime, and signing.
30. `.documents/tasks/30-release-dmg-notarization.md` - DMG, notarization,
    stapling, checksum, and clean-machine verification.
31. `.documents/tasks/31-release-workflow-notes.md` - Tag workflow, release
    uploads, dispatch, and troubleshooting docs.

## Dependency Order

- Tasks 01-02 unlock 03-05.
- Tasks 03-05 unlock 06-10.
- Tasks 06-10 unlock 11-18.
- Tasks 11-18 unlock 19-24.
- Tasks 19-24 unlock 25-31.
- Mac-only verification runs on macOS CI or a Mac host; this Linux workstation
  is used for document updates only.

## Release Gate

- P0 work completes through CI and signed DMG delivery.
- P1 items remain optional only when explicitly marked in their task file.
- The v1 release checklist from the original plan still applies: confirmed
  product decisions, green CI, passing golden/parser/persistence tests, version
  and build correctness, prepared release notes, verified signatures, successful
  notarization, published checksum, clean-machine install and launch, manual
  smoke coverage, and no blocker or data-loss issue left open.

## Out Of Scope For V1

- Importing or round-tripping arbitrary existing `.feature` files.
- Executing BDD tests or integrating with Cucumber runners.
- Cloud sync, accounts, collaboration, or sharing.
- Git repository management.
- Multiple open workspace documents.
- Localization of Gherkin keywords.
- App Store distribution or automatic updates.
