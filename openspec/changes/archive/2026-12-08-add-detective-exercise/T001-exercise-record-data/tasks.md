# Tasks

Nothing is committed unless the user asks. Generated `*.g.dart` and the schema snapshot are committed with their source, per `ARCHITECTURE.md`.

## 1. Table and migration

- [x] 1.1 [feat] Add `lib/db/tables/exercise_records.dart` with `ExerciseRecords` (cascade foreign key to `Thoughts`, `exercise` text, `answers` text, integer millisecond timestamps, unique index on `thoughtId` and `exercise`) and register it on `AppDatabase`; verify `dart run build_runner build` succeeds and `flutter analyze` passes
- [x] 1.2 [feat] Set `schemaVersion` to 3 and wire `from2To3` to create the table and its unique index; run `dart run drift_dev make-migrations`; verify `drift_schemas/default/drift_schema_v3.json` and the regenerated steps file exist and `flutter analyze` passes
- [x] 1.3 [test] Extend the migration test: a version 2 database upgrades to 3 with the new table and keeps its thoughts, and a fresh version 3 database has the same schema; verify `flutter test test/db` passes

## 2. Data access

- [x] 2.1 [feat] Add `ExerciseRecordsDao` in `lib/db/daos/exercise_records_dao.dart` (`watchRecord`, `watchDoneThoughtIds`, `saveRecord` as an upsert that keeps `createdAt`) attached to `AppDatabase`; verify code generation and `flutter analyze` pass
- [x] 2.2 [test] Add `test/db/exercise_records_dao_test.dart` against an in-memory database: a first save creates the record (covers DE-012), saving again leaves one row with the new answers, the first `createdAt` and a later `updatedAt` (covers DE-014), `watchRecord` returns the saved answers (covers DE-013), `watchDoneThoughtIds` lists only thoughts that have a record for that exercise (covers DE-003), a second exercise key for the same thought is a separate record, and deleting the thought removes its records (covers DE-016); verify `flutter test test/db` passes
