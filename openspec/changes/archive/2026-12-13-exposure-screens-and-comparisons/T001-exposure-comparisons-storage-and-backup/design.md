---
status: done
depends_on: []
---

# Design

## Context

See `proposal.md` and `specs/` for motivation and requirements, and `ARCHITECTURE.md` for project foundations.

`AppDatabase` (`lib/db/app_database.dart`) is at Drift schema version 13 with `PRAGMA foreign_keys = ON` in `beforeOpen`. `Exposures` has a unique `(thoughtId, day)` index and cascades on `Thoughts` deletion; `ExposuresDao.saveExposure` updates existing rows in place, preserving `id` and `createdAt`. `BackupDao` (`lib/db/daos/backup_dao.dart`) snapshots, replaces, and wipes all user tables in transactions, and `backup_codec.dart` (`lib/features/settings/logic/backup_codec.dart`) serializes and validates formatVersion 1 JSON backups while keeping newer lists optional for backwards compatibility.

## Goals / Non-Goals

**Goals:**
- Add the `exposure_comparisons` Drift table (schema version 14) with a generated step migration (`from13To14`) and schema snapshot (`drift_schemas/drift_schema_v14.json`).
- Add `ExposureComparisonsDao` for watching, saving (upsert/clear-on-empty), and deleting comparisons, plus `ExposuresDao.watchById(int id)` for reactive detail/edit/comparison screens.
- Ensure deleting an exercise record on a thought (`ExerciseRecordsDao.deleteRecord`) also removes comparisons for that thought's exposures and that exercise.
- Include `exposureComparisons` in JSON Backup export/import (`BackupDao`, `backup_codec.dart`) and atomic `Delete everything`.

**Non-Goals:**
- Any exposure screens, widgets, or routes (handled in T002 and T003).
- Keeping edit history for comparisons.

## Decisions

1. **`ExposureComparisons` table keyed by `(exposureId, exercise)` (`lib/db/tables/exposure_comparisons.dart`)**
   - Columns: `id` (auto-increment PK), `exposureId` (FK to `Exposures.id` with `onDelete: KeyAction.cascade`), `exercise` (`TextColumn`, matching `ExerciseKeys` values), `body` (`TextColumn`, mirroring `DiaryEntries.body` so Dart avoids colliding with Drift's `text()` builder), `createdAt` (`IntColumn`), `updatedAt` (`IntColumn`).
   - Indexes: unique `exposure_comparisons_exposure_exercise_idx` on `(exposureId, exercise)` and `exposure_comparisons_exposure_idx` on `(exposureId)`.
   - *Alternative considered*: Foreign key to `ExerciseRecords.id` instead of storing `exercise` key string. Rejected because `ExerciseRecords` itself keys logically by `(thoughtId, exercise)`, backup JSON is cleaner and more self-describing with `exercise` keys, and retired-exercise filtering on import stays identical to `exerciseRecords`.
   - Because `Exposures` cascades on `Thoughts.id` and `ExposureComparisons` cascades on `Exposures.id`, deleting either an exposure or a thought deletes all linked comparisons automatically. Updating an exposure via `ExposuresDao.saveExposure` updates in place, preserving `id` and keeping comparisons intact.

2. **Cleanup on exercise deletion (`lib/db/daos/exercise_records_dao.dart`)**
   - `ExerciseRecordsDao.deleteRecord(thoughtId, exercise)` runs inside `transaction(...)`:
     1. Finds exposure IDs for `thoughtId` (or executes a subquery delete on `exposureComparisons` where `exposureId.isInQuery(selectOnly(exposures)..addColumns([exposures.id])..where(exposures.thoughtId.equals(thoughtId)))` and `exercise.equals(exercise)`).
     2. Deletes the `exerciseRecords` row for `(thoughtId, exercise)`.
   - Keeps both deletes atomic so no orphan comparison survives when an exercise is removed.

3. **`ExposureComparisonsDao` (`lib/db/daos/exposure_comparisons_dao.dart`)**
   - `watchForExposure(int exposureId)` -> `Stream<Map<String, ExposureComparison>>` (keyed by `exercise`).
   - `watchOne(int exposureId, String exercise)` -> `Stream<ExposureComparison?>`.
   - `saveComparison({required int exposureId, required String exercise, required String text, int? now})`: trims `text`. When empty, deletes any existing row for `(exposureId, exercise)` and returns; when non-empty, updates in place (preserving `createdAt`, setting `body` and `updatedAt`) or inserts if absent.
   - `deleteComparison(int exposureId, String exercise)`.

4. **`ExposuresDao.watchById(int id)` (`lib/db/daos/exposures_dao.dart`)**
   - Adds `Stream<Exposure?> watchById(int id)` so T002 and T003 screens can observe a single exposure reactively by ID.

5. **Backup & Delete everything (`lib/db/daos/backup_dao.dart`, `lib/features/settings/logic/backup_codec.dart`)**
   - Extend `DatabaseSnapshot` with `this.exposureComparisons = const []`.
   - `BackupDao.readAll()` reads `exposureComparisons` ordered by `id`.
   - `BackupDao.deleteAll()` deletes `exposureComparisons` before `exposures` (respecting FK order cleanly).
   - `BackupDao.replaceAll()` inserts `exposureComparisons` after `exposures`.
   - `encodeBackup` writes `'exposureComparisons'` with `{id, exposureId, exercise, text, createdAt, updatedAt}` (staying at `formatVersion: 1`, matching how `exposures` and `dailyBasics` were added).
   - `decodeBackup` reads `'exposureComparisons'` optionally (empty list when key is absent in older backups), ignores unknown extra fields, drops entries whose `exercise` is in `retiredExerciseKeys`, and rejects invalid files (`BackupProblem.damaged`) when any entry has missing/mistyped fields, empty trimmed `text`, unknown `exposureId`, duplicate `id`, or duplicate `(exposureId, exercise)`.

6. **No `ARCHITECTURE.md` deviation**
   - Follows established Drift table, DAO, step-migration, and JSON backup patterns without adding packages or structural changes.

## Risks / Trade-offs

- **Drift step migration & schema snapshot drift** → Run `dart run drift_dev make-migrations` and `dart run build_runner build --delete-conflicting-outputs`, and verify upgrade from v13 to v14 with Drift's schema verifier in `test/drift/`.
- **Deleting an exposure vs updating in place** → `ExposuresDao.saveExposure` already uses `UPDATE` before `INSERT`, so edits never recreate the exposure ID and never cascade-delete comparisons.
