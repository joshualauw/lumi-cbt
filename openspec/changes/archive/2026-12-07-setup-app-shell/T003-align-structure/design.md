---
status: done
depends_on: [T002]
---

# Design

## Context

`ARCHITECTURE.md` was updated after T001 and T002 were built: features get `components/` and `screens/` subfolders, and all non-E2E tests live in `src/tests/` mirroring the source path. The code still has the screens loose at each feature's top level and the two test files in `src/shared/`. This ticket supersedes the test-location wording in the T001 and T002 designs. See `proposal.md`.

## Goals / Non-Goals

**Goals:**
- Files match the Structure section of `ARCHITECTURE.md`.
- Behavior is unchanged: AN-001 to AN-008 and the setup test pass as before.

**Non-Goals:**
- No new features, components or tests.
- No Jest configuration change.
- No rewrite of the done T001/T002 decisions; they keep their original content, with only short pointers to this ticket added where the layout moved.

## Decisions

- **Screens move into `screens/`:** `thoughts-screen.tsx` and `exercises-screen.tsx` go to `src/features/<feature>/screens/`. The route files in `src/app/(tabs)/` update their imports.
- **`components/` is created now,** empty with a `.gitkeep`, so every feature has both required folders. `hooks/` and `data/` are not created; they are optional.
- **Tests move to `src/tests/`, mirroring source:** the navigation test covers routes, so it goes to `src/tests/app/app-navigation.test.tsx`; the setup test has no source file, so it goes to `src/tests/test-setup.test.tsx`. Files in `src/tests/` are never routes, since Expo Router only reads `src/app/`.
- **Plain moves, no git history:** nothing is committed yet, so files are moved directly.
- **`src/shared/` stays,** held by its `.gitkeep`, for later shared code.
- **No Jest config change:** the default test pattern already matches `src/tests/`.

## Risks / Trade-offs

- [Broken imports after moves] → run `tsc`, lint, tests and an Android bundle after the moves.
- [A moved test silently stops running] → check the test count is still 9 and all eight AN tests run by name.
- [`src/tests/app/` could look like routes] → routes come only from `src/app/`; verified by the bundle and the route tests passing.
