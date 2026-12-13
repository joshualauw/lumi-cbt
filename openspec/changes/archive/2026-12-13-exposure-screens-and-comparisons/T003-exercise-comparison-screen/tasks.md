# Tasks

<!-- Tags: feat | fix | test | refactor. [test] tasks end with "(covers XX-001, ...)". Land tests in each group. -->

## 1. Reusable Read-Only Exercise Section Builders and Providers

- [x] 1.1 [refactor] Extract top-level `build*Sections` functions from all five exercise view screens (`control_check_screen.dart`, `body_feelings_screen.dart`, `detective_screen.dart`, `predict_outcome_screen.dart`, `brace_yourself_screen.dart`), wire `readOnlySectionsBuilder` and `exerciseBySlug` on `ExerciseInfo` in `lib/features/exercises/widgets/exercise_catalog.dart`, and add `rawExerciseRecordProvider` (`lib/features/exercises/providers/exercise_providers.dart`) plus `exposureComparisonsDaoProvider`, `exposureComparisonsProvider`, and `exposureComparisonProvider` (`lib/features/exposures/providers/exposure_providers.dart`) — verify `flutter analyze` and existing exercise widget tests pass
- [x] 1.2 [test] Add unit/widget tests in `test/features/exercises/widgets/exercise_catalog_test.dart` verifying `exerciseBySlug` lookup and that `readOnlySectionsBuilder` renders matching read-only content for every exercise type (`Control check`, `Body feelings`, `Detective`, `Predict the outcome`, `Brace yourself`); verify tests pass (covers EC-007, EC-008)

## 2. Exercise Comparisons List on Exposure Detail and Comparison Screen

- [x] 2.1 [feat] Build `lib/features/exposures/widgets/exposure_comparisons_section.dart` (lists only attempted exercises of the parent thought in catalog order with icon, name, `Compared` / `Not compared` badge, full saved `How it compared` text underneath, empty message `"No exercises attempted on this thought yet."`, >= 48px touch targets, and button semantics matching mockup frames `f3` and `f4`) and mount it at the bottom of `ExposureDetailScreen` — verify `flutter analyze` passes
- [x] 2.2 [feat] Build `lib/features/exposures/screens/exercise_comparison_screen.dart` (AppBar with exercise name and no info/edit/delete icons, `ThoughtQuoteCard`, shared read-only exercise sections, distinct vertical gap + `Divider`, `Comparison` section heading, tonal exposure date/score/optional-note card, `How it compared` multiline `TextField`, direct `Save` button saving or clearing on empty and returning to Exposure detail, and missing-target auto-close matching mockup frame `f5`) and register `/exposures/:id/compare/:slug` in `lib/app/router.dart` — verify `flutter analyze` passes
- [x] 2.3 [test] Add widget tests in `test/features/exposures/screens/exercise_comparison_screen_test.dart` and expand `test/features/exposures/screens/exposure_detail_screen_test.dart` covering attempted-only list order, uncompared and compared rows with saved text, empty attempted-exercises state, navigation to Comparison screen, app bar with no view actions, read-only rendering across all five exercises, distinct `Comparison` section with exposure note present or absent, prefilled comparison, no belief rating shown, save new/update/clear/back-discard, per-exposure isolation, cascade cleanup on exposure/thought/exercise delete, live update after exercise edit, missing-target auto-close, and 48px accessibility/spoken labels; verify tests pass (covers EC-001, EC-002, EC-003, EC-004, EC-005, EC-006, EC-007, EC-008, EC-009, EC-010, EC-011, EC-012, EC-013, EC-014, EC-015, EC-016, EC-017, EC-018, EC-019, EC-020, EC-021, EC-022, EC-023, EC-024, EC-025, EC-026)

## 3. Mockup Cleanup and Full Suite Verification

- [x] 3.1 [refactor] Delete throwaway `test/mockups/exposure-screens-and-comparisons_mockup.dart` (keeping `mockup.html` and `frames/*.png`), verify `test/theme/` guard tests, `flutter analyze`, and the full `flutter test` suite pass

## Workflow follow-up

- Run `/opsx-archive` after all tickets are implemented and verified to sync `exposures`, `exposure-history`, `data-backup`, `delete-everything`, and create `exposure-comparisons` main specs, archive the change, and update `GLOSSARY.md` (`Exposures`, `Backup`, `Delete everything`, and new `Exercise comparison` term) via `/domain-expert`.
