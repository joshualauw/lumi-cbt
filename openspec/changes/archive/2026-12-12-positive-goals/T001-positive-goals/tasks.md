# Tasks

<!-- Tags: feat | fix | test | refactor. [test] tasks end with "(covers XX-001, ...)". Land tests in each group. -->

## 1. Data Model, Period Logic, and Providers

- [x] 1.1 [feat] Add `SupplementKeys.positiveGoals` in `lib/features/supplements/logic/supplement_keys.dart`, create `lib/features/supplements/logic/positive_goals.dart` (`GoalScope`, `PositiveGoalDetails`, `PositiveGoalEntry`, period key/formatting/stepping helpers, `positiveGoalTitleError`), and add `positiveGoalsClockProvider` and `positiveGoalsProvider` in `lib/features/supplements/providers/supplement_providers.dart` — verify `flutter analyze` passes
- [x] 1.2 [test] Add unit tests in `test/features/supplements/logic/positive_goals_test.dart` covering JSON serialization/fallback, month/year stepping across year boundaries, period isolation, and title validation/trimming; verify tests pass (covers PG-003, PG-005, PG-006, PG-019, PG-022)

## 2. Goal Card, Dialog, and Positive Goals Screen

- [x] 2.1 [feat] Build `lib/features/supplements/widgets/positive_goal_card.dart` (checkbox toggle, full-text title with strikethrough when done, ellipsis menu with Edit and Delete, 48x48 targets and semantics) and `lib/features/supplements/widgets/positive_goal_dialog.dart` (`Add goal` / `Edit goal` single-field dialog matching mockup frame `f4`) — verify `flutter analyze` passes
- [x] 2.2 [feat] Build `lib/features/supplements/screens/positive_goals_screen.dart` (AppBar with `Positive goals` + `SupplementInfoButton`, `Monthly` / `Yearly` `SegmentedButton`, `< period >` stepper, empty invitations, completion count `"X of Y done"`, checklist, and `Add goal` FAB matching mockup frames `f2` and `f3`) — verify `flutter analyze` passes
- [x] 2.3 [test] Add widget tests in `test/features/supplements/screens/positive_goals_screen_test.dart` covering title bar, Monthly/Yearly defaults and stepping, period isolation, empty states, creation order, full multi-line titles, completion count, 1-tap check/uncheck persistence and order, add/edit/delete dialogs and validation, thought-delete independence, and 48x48 accessibility; verify tests pass (covers PG-001, PG-002, PG-003, PG-004, PG-005, PG-006, PG-007, PG-008, PG-009, PG-010, PG-011, PG-012, PG-013, PG-014, PG-015, PG-016, PG-017, PG-018, PG-019, PG-020, PG-021, PG-022, PG-023, PG-024, PG-025, PG-026, PG-027, PG-028, PG-029, PG-030)

## 3. Supplements Catalog Registration and Verification

- [x] 3.1 [feat] Register `positiveGoalsSupplement` (`Icons.flag_outlined`, `"Positive goals"`, `"Monthly and yearly goals you can check off"`) as the fifth entry in `supplementCatalog` (`lib/features/supplements/widgets/supplement_catalog.dart`, matching mockup frame `f1`) and delete throwaway `test/mockups/positive-goals_mockup.dart` — verify `flutter analyze` and `test/theme/` guard tests pass
- [x] 3.2 [test] Update `test/features/supplements/screens/supplements_screen_test.dart` to verify the fifth `Positive goals` card, order after `Assertiveness regulator`, and navigation to `PositiveGoalsScreen`; run full `flutter test` suite (covers SL-022, SL-023, SL-024)

## Workflow follow-up

- Run `/opsx-archive` to sync `supplement-list` and create `positive-goals` main specs, archive the change, and update `GLOSSARY.md` (`Supplements` table) via `/domain-expert`.
