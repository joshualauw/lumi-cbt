---
status: done
depends_on: []
---

# Design

## Context

Drift on SQLite at schema version 9, step migrations generated from `drift_schemas/` snapshots. Exercise answers live in the generic `exercise_records` table, one row per thought and exercise key, answers as JSON text (`lib/db/tables/exercise_records.dart`). Predict and test rows use the key `predict_and_test`. The backup codec (`lib/features/settings/logic/backup_codec.dart`) reads `exerciseRecords` with any exercise key and rejects duplicates of `(thoughtId, exercise)`. See proposal.md and the spec `data-backup` (DB-052 to DB-054).

## Goals / Non-Goals

**Goals:**
- Delete every saved Predict and test record from an existing database.
- Let an old backup with such records import, leaving them out.

**Non-Goals:**
- No UI change; the app screens for Predict and test are removed in T002.
- No keeping or converting old answers into Brace yourself.

## Decisions

- **Schema 10, data only.** `from9To10` runs `DELETE FROM exercise_records WHERE exercise = 'predict_and_test'`. No table or index changes, so the snapshot `drift_schema_v10.json` equals v9's. `make-migrations` still writes the snapshot and the generated step files, which are committed per ARCHITECTURE.md. The migration is tested with the generated migration helpers: a v9 database holding a Predict and test and a Detective record opens at v10 with only the Detective left (no spec scenario; the behavior is the migration itself).
- **One list of retired keys**, `retiredExerciseKeys = {'predict_and_test'}` in `lib/db/retired_exercise_keys.dart`, used by both the migration and the backup codec, so a retired key is named in one place. It lives in `db/` because the migration is there and `settings` already depends on `db/`. Alternative: keep the key in the exercises feature and import it from settings. Rejected: it would add a feature to feature import, and the exercises feature must lose the key in T002 anyway.
- **Skip at read, not at write.** The codec drops records whose exercise is in `retiredExerciseKeys` right after reading the list, before the duplicate and thought checks, so a retired record can never make a file "damaged" and never reaches the database or a later export (DB-052, DB-053). A thought left with no records keeps everything else (DB-054).
- **Why not drop every unknown key.** A backup from a newer Lumi could hold an exercise this build has not got; silently dropping it would lose data. An explicit retired list only drops what was deliberately removed.
- **Order of tickets.** This ticket leaves the old Predict and test screens in place; after it, the old form still works and could save a new record. T002 removes the screens in the same release, so that window is only between two applied tickets, not a shipped state.
- **No deviation from ARCHITECTURE.md.**

## Risks / Trade-offs

- [The migration deletes data for good] → It is what the user asked for ("delete the exercise and all data inside it"), and the user has no meaningful records. A Backup taken before updating still imports, with those records left out.
- [A future exercise reuses the key `predict_and_test`] → The retired list is permanent; a new exercise must pick a different key, as the key comment in `exercise_keys.dart` already says keys are never reused.
