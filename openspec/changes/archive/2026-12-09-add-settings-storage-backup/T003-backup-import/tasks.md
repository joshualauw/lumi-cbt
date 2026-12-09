# Tasks

## 1. Validation and replace

- [x] 1.1 [feat] In `backup_codec.dart` add `decodeBackup` and `BackupFormatException` (notLumi, newerVersion, damaged) with the checks and messages in the design; verify `flutter analyze` is clean
- [x] 1.2 [test] Add codec tests: not JSON and a non-object, JSON without the lumi marker, a higher formatVersion, a missing field, a wrong type, a rating outside 0 to 10, an unknown priority, duplicate thought ids, a rating or record pointing to a missing thought, a duplicate exercise record for one thought, and a good file round-tripping through `encodeBackup`; verify the tests pass (covers DB-009, DB-010, DB-011, DB-012, DB-013)
- [x] 1.3 [feat] Add `BackupDao.replaceAll(snapshot)` deleting all rows and inserting the snapshot with its ids in one transaction, and run `dart run build_runner build`; verify the generated files are updated and `flutter analyze` is clean
- [x] 1.4 [test] Add DAO tests with an in-memory database: everything old is gone and only the snapshot's rows exist, ratings and exercise records stay tied to their thoughts, a failure partway (a record pointing to a missing thought) leaves the old data untouched, and a thought captured afterwards gets a fresh id; verify the tests pass (covers DB-020, DB-022, DB-023, DB-024)

## 2. Import flow

- [x] 2.1 [feat] Add `pick()` to `BackupFileService` and its `file_picker` implementation, and to the fake in `test/helpers/`; verify `flutter analyze` is clean
- [x] 2.2 [feat] Create `confirmReplace` in `lib/features/settings/widgets/`: the Replace everything modal with the file name, the thought count, one short cannot-be-undone line, and Cancel and Replace, matching the mockup frame "Confirmation modal for import"; verify `flutter analyze` is clean
- [x] 2.3 [feat] Add `import()` to `StorageActions` and wire Import data in the Storage section: pick, decode, confirm, replace, then Imported n thoughts, the format message, or Could not import the backup, matching the mockup frame "Messages after an import"; verify the tests in 2.4 pass
- [x] 2.4 [test] Add widget tests under `test/features/settings/`: a closed file dialog does nothing, each bad file shows its message and changes nothing, a good file shows the short modal naming the file and the count, Cancel and tapping outside change nothing, Replace shows exactly the file's thoughts and Imported n thoughts, exercise doneness and rating history come back, a failing replace keeps the old data, and the actions are disabled while importing; verify the tests pass (covers DB-009, DB-010, DB-011, DB-012, DB-013, DB-014, DB-015, DB-016, DB-017, DB-018, DB-019, DB-020, DB-021, DB-022, DB-023, DB-024, SE-010, SE-011)
- [x] 2.5 [test] Run `flutter analyze` and the whole `flutter test` suite; verify both pass

## Workflow follow-up

- Archive the change once all four tickets are done; foundation docs are updated at archive through `/domain-expert` and `/architect`.
