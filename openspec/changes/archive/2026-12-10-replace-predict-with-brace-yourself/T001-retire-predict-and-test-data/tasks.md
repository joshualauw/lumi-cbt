# Tasks

## 1. Delete the saved records

- [x] 1.1 [feat] Add `lib/db/retired_exercise_keys.dart` with `retiredExerciseKeys = {'predict_and_test'}` and a one-line comment that a retired key is never reused; verify `flutter analyze` is clean
- [x] 1.2 [feat] Bump `schemaVersion` to 10 in `lib/db/app_database.dart` and add `from9To10`, which deletes the `exercise_records` rows whose `exercise` is in `retiredExerciseKeys`; run `dart run drift_dev make-migrations` and keep the generated snapshot and step files; verify analyze is clean and the existing migration tests still compile
- [x] 1.3 [test] Add a migration test: a version 9 database holding a Predict and test record and a Detective record opens at version 10 with only the Detective record left, and update the schema-version and table-list assertions in the existing migration tests; verify `flutter test test/db test/drift` passes

## 2. Leave retired records out of an imported backup

- [x] 2.1 [feat] In `lib/features/settings/logic/backup_codec.dart`, drop exercise records whose exercise is in `retiredExerciseKeys` right after reading the list and before the duplicate and thought checks; verify a file holding one still decodes
- [x] 2.2 [test] Codec and round-trip tests: a backup with a Predict and test and a Detective record imports with only the Detective stored, a new export of it holds no Predict and test record, and a thought whose only record was a Predict and test imports with its ratings; verify the tests pass (covers DB-052, DB-053, DB-054)
