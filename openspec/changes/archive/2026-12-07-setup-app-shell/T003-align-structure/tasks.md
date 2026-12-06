# Tasks

T003 is a refactor with no behavior change; its tests are existing ones moved, covering the same scenarios.

## 1. Feature folders

- [x] 1.1 [refactor] Move the two placeholder screens into `src/features/thoughts/screens/` and `src/features/exercises/screens/`, add an empty `components/` (with `.gitkeep`) to each feature, and update the imports in the `src/app/(tabs)/` route files; verify `npx tsc --noEmit` passes, `npx expo export --platform android` bundles, and no files are left at a feature's top level

## 2. Tests

- [x] 2.1 [refactor] Move `app-navigation.test.tsx` to `src/tests/app/` and `test-setup.test.tsx` to `src/tests/`, fixing their imports; verify `npm test` runs 9 tests and passes, and no `*.test.*` file remains outside `src/tests/`
- [x] 2.2 [test] Confirm each navigation scenario still runs by name after the move; verify `npx jest --verbose` lists all eight AN tests as passing (covers AN-001, AN-002, AN-003, AN-004, AN-005, AN-006, AN-007, AN-008)

## 3. Integration

- [x] 3.1 [refactor] Run `npm run lint`, `npx tsc --noEmit`, `npm test` and the Android bundle together, and compare `src/` to the Structure section of `ARCHITECTURE.md`; verify all pass and the tree matches
