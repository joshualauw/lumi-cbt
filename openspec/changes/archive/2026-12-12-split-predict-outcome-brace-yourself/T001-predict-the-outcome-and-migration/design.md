---
status: done
depends_on: []
---

# Design

## Context

See `proposal.md` and `specs/` for motivation and requirements, and `ARCHITECTURE.md` for project foundations.

Currently `ExerciseKeys.braceYourself` (`'brace_yourself'`) stores `{action, worst, best, likely}` in `exercise_records`, `AppDatabase.schemaVersion` is `12`, and `exerciseCatalog` registers four exercises (`Control check`, `Body feelings`, `Detective`, `Brace yourself`).

## Goals / Non-Goals

**Goals:**
- Introduce `Predict the outcome` (`ExerciseKeys.predictOutcome = 'predict_outcome'`, slug `predict-the-outcome`, icon `Icons.visibility_outlined`, 3-part doneness) and register it before `Brace yourself` in `exerciseCatalog`.
- Migrate existing Drift `exercise_records` rows (`schemaVersion` 12 → 13) so legacy `brace_yourself` records split cleanly into `predict_outcome` + `brace_yourself`.
- Split legacy `brace_yourself` records identically during JSON Backup import in `backup_codec.dart`.

**Non-Goals:**
- Redesigning `Brace yourself` with `Possible solutions` (handled in `T002`, which depends on this ticket).
- Changing Backup `formatVersion` (stays `1`).

## Decisions

1. **Pure-Dart `PredictOutcomeAnswers` and 3-part doneness**
   - Add `ExerciseKeys.predictOutcome = 'predict_outcome'` in `lib/features/exercises/logic/exercise_keys.dart`.
   - Create `lib/features/exercises/logic/predict_outcome_answers.dart` (`PredictOutcomeAnswers` with `worst`, `best`, `likely`, `toJson()`, `fromJson()`, and `cleanPredictOutcome(...)`) and `lib/features/exercises/logic/doneness/predict_outcome_parts.dart` (`worst`, `best`, `likely` labeled `'The worst that could happen'`, `'The best that could happen'`, `'What is most likely'`).
   - Add `predictOutcomeRecordProvider` in `lib/features/exercises/providers/exercise_providers.dart`.
   - Create `PredictOutcomeFormScreen` and `PredictOutcomeScreen` reusing `ExerciseFormLoader`, `ExerciseViewScaffold`, `ExerciseTextSection`, `ExerciseInfoButton`, and `ThoughtQuoteCard`.
   - Register `predictOutcomeExercise` (`Icons.visibility_outlined`) in `exerciseCatalog` between `detectiveExercise` and `braceYourselfExercise`.
   - *Alternative considered*: Giving `Predict the outcome` the `'brace_yourself'` key and creating a new key for `Brace yourself`. Rejected so stored keys match display names cleanly.

2. **Shared legacy-split helper (`splitLegacyBraceYourself`)**
   - Add a pure-Dart helper in `lib/features/exercises/logic/legacy_brace_yourself_split.dart` that detects a legacy payload (a JSON map containing `'worst'`, `'best'`, or `'likely'` and no `'solutions'` key) and returns:
     - `predictOutcomeJson`: `{"worst": ..., "best": ..., "likely": ...}` when at least one of those three trimmed strings is non-empty, or when all four legacy fields (`action`, `worst`, `best`, `likely`) are empty; `null` otherwise.
     - `braceYourselfJson`: `{"action": action, "solutions": []}` when trimmed `action` is non-empty; `null` otherwise.
   - Using one shared helper ensures Drift migration and Backup import apply identical rules.

3. **Drift `from12To13` migration**
   - Bump `AppDatabase.schemaVersion` to `13`, generate `drift_schemas/drift_schema_v13.json` and step helpers via `dart run drift_dev make-migrations`.
   - In `from12To13`: query `exercise_records` rows with `exercise = 'brace_yourself'` ordered by `id`, plus existing `thought_id`s with `exercise = 'predict_outcome'`. For each legacy row:
     - If `predictOutcomeJson != null` and that `thought_id` does not yet have a `'predict_outcome'` row, insert it preserving `created_at` and `updated_at`.
     - If `braceYourselfJson != null`, update the `'brace_yourself'` row's `answers` to `braceYourselfJson`; otherwise delete the `'brace_yourself'` row.
   - Until `T002` lands, `BraceYourselfAnswers.fromJson` ignores the extra `'solutions'` key and reads `'action'` cleanly.

4. **Backup import split (`lib/features/settings/logic/backup_codec.dart`)**
   - During `decodeBackup`, after skipping `retiredExerciseKeys`, track `maxRecordId` and the set of `thoughtId`s that already contain an explicit `'predict_outcome'` record.
   - For each `'brace_yourself'` record whose `answers` matches the legacy shape:
     - Emit `'predict_outcome'` (if `predictOutcomeJson != null` and the thought does not already have one).
     - Emit `'brace_yourself'` (if `braceYourselfJson != null`).
     - When a single legacy record emits both rows, reuse the original `id` for one and assign `++maxRecordId` for the other so `BackupDao.replaceAll` never collides on primary key `id`.

5. **No `ARCHITECTURE.md` deviation**
   - Uses existing Drift `stepByStep` migrations, `exerciseCatalog`, and `backup_codec.dart` patterns.

## Risks / Trade-offs

- **Legacy record with only `action` filled** → `predictOutcomeJson` is `null`, avoiding phantom `0/3 done` cards on `Predict the outcome`.
- **Legacy record with all four fields empty** → Preserved as an empty `Predict the outcome` (`0/3 done`) rather than silently lost, while removing the empty `Brace yourself` row.
