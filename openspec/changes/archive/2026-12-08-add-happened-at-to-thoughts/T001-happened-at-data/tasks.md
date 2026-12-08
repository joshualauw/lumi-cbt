# Tasks

Nothing is committed unless the user asks. Generated `*.g.dart`, the steps file, the test helpers under `test/drift/` and the schema snapshot are committed with their source, per `ARCHITECTURE.md`. DAO and migration tests use a Drift in-memory database in plain `test()`.

## 1. Column and migration

- [x] 1.1 [feat] Add `happenedAt` (a required integer, no default) to `Thoughts` in `lib/db/tables/thoughts.dart`, run `dart run build_runner build`, set `schemaVersion` to 4, run `dart run drift_dev make-migrations`, and wire `from3To4` with `m.alterTable(TableMigration(...))` whose `columnTransformer` fills `happenedAt` from `createdAt`; verify `drift_schemas/default/drift_schema_v4.json` and the regenerated steps file exist and `flutter analyze` passes for `lib/db` (DAO callers are fixed in 2.1)
- [x] 1.2 [test] Extend `test/db/app_database_migration_test.dart`: a version 3 database with a thought, its belief rating and an exercise record upgrades to 4, every thought's `happenedAt` equals its `createdAt`, and the rating and the exercise record are still there; a fresh version 4 database has the same tables; update the version assertion in `app_database_test.dart` to 4; verify `flutter test test/db` passes (covers none: a data migration with no spec scenario of its own)

## 2. Data access

- [x] 2.1 [feat] In `ThoughtsDao` add `happenedAt` to `ThoughtSummary` (required) and to the summary query, give `createThought` an optional `happenedAt` that defaults to the same timestamp as the save time, give `updateThoughtText` an optional `happenedAt` that is left alone when null, never writing `created_at` or any rating, and order the list by `happened_at`, then `created_at`, then `id`, all descending; update `picker_order_test.dart`'s hand-built `ThoughtSummary`; verify code generation and `flutter analyze` pass
- [x] 2.2 [test] Extend `test/db/thoughts_dao_test.dart`: a thought saved without a date has `happenedAt` equal to its save time, a thought saved with an earlier `happenedAt` keeps its real `createdAt` and its first rating is still stamped at the save time, the list is ordered by `happenedAt` so an earlier-happened thought saved later is listed below, ties fall back to `createdAt` then id, updating with a `happenedAt` changes only it and `updatedAt`, and updating without one leaves it; verify `flutter test test/db test/features/exercises/logic` passes (covers TL-002, TL-022, TC-030, ET-016)

## 3. Whole suite

- [x] 3.1 [test] Run the whole suite and the analyzer; fix anything the new required field broke; verify `flutter test` and `flutter analyze` pass (covers TL-004 still holding)
