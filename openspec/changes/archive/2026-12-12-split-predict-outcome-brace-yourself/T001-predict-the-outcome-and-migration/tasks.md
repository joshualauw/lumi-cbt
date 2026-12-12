# Tasks

<!-- Tags: feat | fix | test | refactor. [test] tasks end with "(covers XX-001, ...)". Land tests in each group. -->

## 1. Predict the Outcome Model, Doneness, and Legacy Split Logic

- [x] 1.1 [feat] Add `ExerciseKeys.predictOutcome` in `lib/features/exercises/logic/exercise_keys.dart`, create `lib/features/exercises/logic/predict_outcome_answers.dart` (`PredictOutcomeAnswers`, `cleanPredictOutcome`), `lib/features/exercises/logic/doneness/predict_outcome_parts.dart` (3 parts), `lib/features/exercises/logic/legacy_brace_yourself_split.dart`, and `predictOutcomeRecordProvider` in `lib/features/exercises/providers/exercise_providers.dart` — verify `flutter analyze` passes
- [x] 1.2 [test] Add unit tests in `test/features/exercises/logic/predict_outcome_answers_test.dart`, `test/features/exercises/logic/doneness/predict_outcome_parts_test.dart`, and `test/features/exercises/logic/legacy_brace_yourself_split_test.dart` covering JSON round-trip/fallback, trimming, 3-part doneness, and legacy split cases; verify tests pass (covers PO-004, PO-005, PO-006, PO-007, ED-005, ED-035, ED-036, ED-037, ED-038)

## 2. Drift v13 Migration and Legacy Backup Import Split

- [x] 2.1 [feat] Bump `AppDatabase.schemaVersion` to `13` in `lib/db/app_database.dart`, run `dart run drift_dev make-migrations`, implement `from12To13` using `splitLegacyBraceYourself`, and update `lib/features/settings/logic/backup_codec.dart` to split legacy `brace_yourself` records on import (assigning unique synthetic IDs when splitting into two records) — verify `flutter analyze` passes
- [x] 2.2 [test] Add Drift v12→v13 migration tests in `test/db/app_database_migration_test.dart` and legacy split import tests in `test/features/settings/logic/backup_codec_test.dart`; verify tests pass (covers DB-066, DB-067, DB-068)

## 3. Predict the Outcome Screens and Catalog Registration

- [x] 3.1 [feat] Build `lib/features/exercises/screens/predict_outcome_form_screen.dart` (matching mockup frame `f2`) and `lib/features/exercises/screens/predict_outcome_screen.dart` (matching mockup frame `f3`), and register `predictOutcomeExercise` (`Icons.visibility_outlined`, `'predict-the-outcome'`) before `braceYourselfExercise` in `lib/features/exercises/widgets/exercise_catalog.dart` (matching mockup frame `f1`) — verify `flutter analyze` and `test/theme/` guard tests pass
- [x] 3.2 [test] Add widget tests in `test/features/exercises/screens/predict_outcome_form_test.dart`, `test/features/exercises/screens/predict_outcome_view_test.dart`, and `test/features/exercises/screens/predict_outcome_delete_test.dart`, and update `test/features/exercises/widgets/thought_exercises/thought_exercises_section_test.dart` and `test/shared/intro_sheet_test.dart` for 5 exercises, canonical order, eye icon, and `Predict the outcome` intro sheet; verify tests pass (covers PO-001, PO-002, PO-003, PO-008, PO-009, PO-010, PO-011, PO-012, PO-013, PO-014, PO-015, PO-016, PO-017, PO-018, PO-019, PO-020, PO-021, PO-022, PO-023, PO-024, PO-025, PO-026, PO-027, TD-040, TD-041, TD-042, TD-043, TD-044, TD-045, TD-046, TD-047, TD-048, TD-068, TD-069, TD-070, TD-071, TD-072, TD-073, TD-082, TD-083, IS-002, IS-003, IS-013, IS-015, IS-031, IS-038)
