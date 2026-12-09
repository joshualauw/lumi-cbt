# Tasks

## 1. Schema

- [x] 1.1 [feat] Remove `happenedAt` from the `Thoughts` table in `lib/db/tables/thoughts.dart`, set `schemaVersion` to 6 in `app_database.dart` with a `from5To6` step that drops `happened_at`, then run `dart run drift_dev make-migrations` and `dart run build_runner build`; verify `drift_schemas/default/drift_schema_v6.json`, the steps file and the generated files are written and `flutter analyze` is clean
- [x] 1.2 [feat] Remove `happenedAt` from `ThoughtSummary`, `_summarySql` and `_toSummary` in `thoughts_dao.dart` and delete the temporary `happenedAt: timestamp` line in `createThought`; verify `flutter analyze` is clean
- [x] 1.3 [test] Add a v5 to v6 case to `test/db/app_database_migration_test.dart`: a v5 database with thoughts, ratings and records migrates, the `happened_at` column is gone, and every thought keeps its text, priority, created time, its ratings and its exercise records; verify the tests pass

## 2. Backup

- [x] 2.1 [feat] In `backup_codec.dart` stop writing `happenedAt` and stop reading it in `decodeBackup`, leaving every other check as it is; verify `flutter analyze` is clean
- [x] 2.2 [test] Update `test/features/settings/logic/backup_codec_test.dart`, `test/db/backup_dao_test.dart` and `test/helpers/backup_files.dart`: a new export has no `happenedAt`, a round trip is unchanged, a file with an extra field on a thought, a rating and an exercise record decodes to the same rows as without it, and an older file that still carries `happenedAt` decodes and its thoughts keep their saved time; verify the tests pass (covers DB-009, DB-025, DB-026)
- [x] 2.3 [test] Update the import widget tests under `test/features/settings/screens/` so a file with unknown fields, and an older file with `happenedAt`, imports and shows the thoughts; verify the tests pass (covers DB-025, DB-026)
- [x] 2.4 [test] Run `flutter analyze` and the whole `flutter test` suite; verify both pass, and run `flutter build apk --debug`; verify it builds

## Workflow follow-up

- Archive the change once all three tickets are done; GLOSSARY.md is updated at archive through `/domain-expert` (the Happened at term becomes Created at; the Thought term and the Thought capture row drop "when it happened"), never by a task.
