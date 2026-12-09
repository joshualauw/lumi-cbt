# Tasks

## 1. Data and codec

- [x] 1.1 [feat] Add `file_picker` to `pubspec.yaml`, run `flutter pub get` and read the installed version's save and pick API; verify `flutter pub get` succeeds and note the calls to use in the file service
- [x] 1.2 [feat] Create `lib/db/daos/backup_dao.dart` with `readAll()` returning a `DatabaseSnapshot` of the three tables read in one transaction, register it on `AppDatabase` and run `dart run build_runner build`; verify the generated files are updated and `flutter analyze` is clean
- [x] 1.3 [feat] Create `lib/features/settings/logic/backup_codec.dart` with `encodeBackup(snapshot, exportedAt)` producing the JSON described in the design; verify `flutter analyze` is clean
- [x] 1.4 [test] Add tests under `test/features/settings/logic/` and `test/db/` for the DAO read and the codec: the app marker, formatVersion 1, the export time, the three lists with every field, ids kept so a rating and a record carry their thought's id, answers kept exactly, empty lists when nothing is recorded, data unchanged after reading; verify the tests pass (covers DB-005, DB-006, DB-007, DB-008)

## 2. Export flow

- [x] 2.1 [feat] Create the `BackupFileService` interface, its `file_picker` implementation and `backupFileServiceProvider`; verify `flutter analyze` is clean
- [x] 2.2 [feat] Create the `StorageActions` notifier with a busy flag and `export()`: name `lumi-backup-YYYY-MM-DD.json`, encode, save, return Backup saved, nothing when the dialog is closed, Could not save the backup on failure; verify the tests in 2.5 pass
- [x] 2.3 [feat] Wire Export data in `storage_section.dart`: tap runs the export, the three tiles are disabled and a progress indicator shows while busy, and the returned message shows in a SnackBar, matching the mockup frames "Messages after an export" and "While an action runs"; verify the tests in 2.5 pass
- [x] 2.4 [test] Add a fake `BackupFileService` under `test/helpers/` for tests; verify it records the name and bytes it is given
- [x] 2.5 [test] Add tests under `test/features/settings/`: the suggested name for a given date, a saved file shows Backup saved, a closed dialog shows nothing and saves nothing, a failing service shows Could not save the backup, stored data is untouched, the actions are disabled with an indicator while exporting and enabled after; verify the tests pass (covers DB-001, DB-002, DB-003, DB-004, DB-005, SE-010, SE-011)
- [x] 2.6 [test] Run `flutter analyze` and the whole `flutter test` suite; verify both pass

## Workflow follow-up

- Archive the change once all four tickets are done; foundation docs are updated at archive through `/domain-expert` and `/architect`.
