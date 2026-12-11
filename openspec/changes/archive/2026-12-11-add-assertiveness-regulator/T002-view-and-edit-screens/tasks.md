# Tasks

## 1. View Screen

- [x] 1.1 [feat] Build `AssertivenessRegulatorScreen` in `lib/features/supplements/screens/assertiveness_regulator_screen.dart` matching mockup frames `f2` and `f3`: wrapping title app bar (`Assertiveness regulator`), info icon to the left of pencil (`Edit assertiveness regulator`), empty state with `Start writing` button when all three lists are empty, and three read-only sections (`I'm more passive in situations where`, `I'm more assertive in situations where`, `I'm more aggressive in situations where`) showing outlined cards in order or muted `"None written yet"` for empty sections; verify with `flutter analyze`
- [x] 1.2 [test] Add widget tests in `test/features/supplements/screens/assertiveness_regulator_screen_test.dart` for app bar actions, empty state, `Start writing`, section order, full multi-line card text, muted empty section, read-only taps, info icon placement/touch targets, and intro sheet; verify `flutter test test/features/supplements/screens/assertiveness_regulator_screen_test.dart` passes (covers AR-001, AR-002, AR-003, AR-004, AR-005, AR-006, AR-007, AR-019, IS-028, IS-030)

## 2. Edit Screen

- [x] 2.1 [feat] Build `AssertivenessRegulatorEditScreen` in `lib/features/supplements/screens/assertiveness_regulator_edit_screen.dart` matching mockup frame `f4`: wrapping title app bar (`Edit assertiveness regulator`, no info icon), three unlimited `LineListField` sections with mode-and-position labels (`Passive situation n`, `Remove passive situation n`, etc.) and `Add a situation`, and a full-width 48dp `Save` button that saves via `replaceEntries` and returns to the view screen; verify with `flutter analyze`
- [x] 2.2 [test] Add widget tests in `test/features/supplements/screens/assertiveness_regulator_edit_screen_test.dart` covering prefilled fields, adding past ten items with no cap, removing fields, saving edits, trimming/dropping blanks, saving all empty, leaving without saving, no info icon, spoken labels, and 48dp touch targets; verify `flutter test test/features/supplements/screens/assertiveness_regulator_edit_screen_test.dart` passes (covers AR-008, AR-009, AR-010, AR-011, AR-012, AR-013, AR-014, AR-018, AR-019, IS-029)

## 3. Catalog Registration and Integration

- [x] 3.1 [feat] Register `assertivenessRegulatorSupplement` (4th entry after `peopleAroundMeSupplement`, `Icons.tune`, hint `"Situations where you tend to be passive, assertive, or aggressive"`, intro sheet copy matching mockup frame `f5`, `openBuilder`, and `editBuilder`) in `lib/features/supplements/widgets/supplement_catalog.dart` matching mockup frame `f1`; verify `flutter analyze` passes
- [x] 3.2 [test] Update/add Supplements list and intro-sheet widget tests in `test/features/supplements/screens/supplements_screen_test.dart` and `test/shared/intro_sheet_test.dart` verifying the 4th card order, tune icon, hint, opening the screen, and intro sheet content; verify `flutter test` passes across the full suite (covers SL-019, SL-020, SL-021, IS-028, IS-029, IS-030)

## Workflow follow-up

- Delete the throwaway mockup script `test/mockups/add_assertiveness_regulator_mockup.dart` before archiving so future refactors in `lib/` never break it (keep `mockup.html` and `frames/*.png`).
- Archive the change with `/opsx-archive` and update `GLOSSARY.md` via `/domain-expert` after archive completes.
