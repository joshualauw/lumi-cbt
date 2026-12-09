---
status: done
depends_on: [T001]
---

# Design

## Context

The database is Drift/SQLite (`lib/db/app_database.dart`, schema 5) with tables `thoughts`, `belief_ratings` and `exercise_records`; all queries live in DAOs under `lib/db/daos/`, and Drift generates `*.g.dart` files that are committed (`dart run build_runner build`). Foreign keys are on. No package reads or writes user files. Providers are Riverpod; tests override `databaseProvider` with an in-memory database. See proposal.md - Why, and the specs `data-backup` and `settings`.

## Goals / Non-Goals

**Goals:**
- Export data writes the JSON backup through Android's save dialog, with the busy state and messages in the mockup.
- The JSON codec and the file service exist so T003 can reuse them.

**Non-Goals:**
- No import, validation of foreign files or confirmation yet (T003).
- No encryption, share sheet or scheduled backup.

## Decisions

- **Dependency**: add `file_picker`. The installed version 13 uses static calls: `FilePicker.saveFile(fileName:, bytes:, mimeType:)` returns the saved `Uri` or null when the dialog is closed, and `FilePicker.pickFile(type: FileType.custom, allowedExtensions: ['json'])` returns a `PlatformFile` (with `name` and `readAsBytes()`) or null. Android's own dialogs need no storage permission and no manifest change. This is a new library, so it is one of the ARCHITECTURE.md updates listed in the proposal (not edited here).
- **Snapshot**: `BackupDao` (new, `lib/db/daos/backup_dao.dart`) with `readAll()` returning a `DatabaseSnapshot` of the three Drift row lists, read in one transaction so the lists agree with each other. Rationale: queries stay in DAOs; the codec and UI never touch tables.
- **Codec**: `lib/features/settings/logic/backup_codec.dart`, pure Dart. `encodeBackup(snapshot, exportedAt)` returns a pretty-printed JSON string: `{app: "lumi", formatVersion: 1, exportedAt, thoughts, beliefRatings, exerciseRecords}`, every column of every row by its Dart field name, `priority` as its name or null, and `answers` as the stored string untouched. Ids are kept so links survive. A `const backupFormatVersion = 1` lives beside it. Rationale: pure, so it is unit-tested without Flutter.
- **File service**: `BackupFileService` (abstract) with `Future<bool> save({required String fileName, required Uint8List bytes})`, true when written and false when the user closed the dialog. The default `FilePickerBackupFileService` wraps `file_picker`; a `backupFileServiceProvider` lets tests override it with a fake that records bytes. Alternative: calling the plugin from the widget, rejected because plugins cannot run in widget tests.
- **Controller**: `StorageActions` is a Riverpod `Notifier` with a busy flag and one method per action, each returning the message to show (or null). The Storage section watches busy to disable the three tiles and show a `LinearProgressIndicator` (SE-010, SE-011), and shows the returned message in a `SnackBar`. T003 and T004 add their methods to it. File name: `lumi-backup-YYYY-MM-DD.json` from an injectable clock provider.
- **Errors**: any exception from the DAO or the file service becomes "Could not save the backup"; a false from the service shows nothing (DB-003, DB-004).
- **No deviation from ARCHITECTURE.md** beyond the new library and the Storage backup row, both listed as foundation-doc updates in the proposal.

## Risks / Trade-offs

- [The plugin's API differs from what is assumed] → Task 1.1 reads the installed package first, and only the default service touches it.
- [Large data makes the JSON big] → A single user's thoughts are small; the string is built in memory.
- [The file is plain text in a shared folder] → The Storage section says so (SE-005); encryption stays out of scope.
