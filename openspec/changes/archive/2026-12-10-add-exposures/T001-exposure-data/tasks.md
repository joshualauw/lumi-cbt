# Tasks

## 1. Table and migration

- [x] 1.1 [feat] Add `lib/db/tables/exposures.dart` (`id`, `thought_id` referencing `thoughts` with cascade delete, `day`, `score`, `note` default empty, `created_at`, `updated_at`, a unique index on `(thought_id, day)` and an index on `day`), register it in `AppDatabase`, raise `schemaVersion` to 9 and add `from8To9` creating the table and both indexes; run `dart run build_runner build` and `dart run drift_dev make-migrations`, and verify `flutter analyze` is clean and `drift_schemas/` has the version 9 snapshot
- [x] 1.2 [test] Extend the migration tests so a version 8 database with a thought, a rating, a supplement item and a diary entry upgrades to 9 with all of that data intact and an empty `exposures` table, and update the tests that assert the schema version and the fresh database's table list; verify the generated drift migration test and `test/db/app_database_migration_test.dart` pass (covers none: schema-only, no scenario describes it)

## 2. Score helpers and the DAO

- [x] 2.1 [feat] Add `lib/features/exposures/logic/exposure_score.dart` with `exposureScoreMin` 0, `exposureScoreMax` 10, `formatScore(9)` returning "9/10" and `spokenScore(9)` returning "9 out of 10"; verify with the test in 2.4
- [x] 2.2 [feat] Add `ExposuresDao` in `lib/db/daos/` with `watchDay` (that day's exposures joined with the thought's situation and anxious thought, by created time then id), `watchForThought` (newest day first), `findForDay`, `saveExposure` (insert, or update in place keeping `created_at`, in one transaction; `ArgumentError` for a score outside 0 to 10) and `deleteExposure`; register it in `AppDatabase` and regenerate; verify with the test in 2.3
- [x] 2.3 [test] Add `test/db/exposures_dao_test.dart` on the in-memory database: saving the same thought and day twice leaves one exposure with the latest score and note, two thoughts on one day and one thought on two days are all kept, `created_at` is unchanged by an edit while `updated_at` moves, a score of 0 is stored and 11 or -1 is refused, `watchDay` returns only that day in the order added with the thought's current text, `watchForThought` returns newest day first and only that thought's, a deleted exposure leaves no row and its thought can be saved again that day, and deleting the thought deletes its exposures (covers EX-003, EX-024, EX-025, EX-026, EX-027, EX-035, EX-036, EH-004, EH-007)
- [x] 2.4 [test] Unit-test the score helpers: `formatScore` and `spokenScore` for 0, 9 and 10 (covers EX-040)
