---
status: done
depends_on: [T002]
---

# Design

## Context

T002 added `BackupDao.readAll()`, `DatabaseSnapshot`, the JSON codec, `BackupFileService` (save only), the `StorageActions` notifier with its busy flag, and the Storage section. Foreign keys are on and `exercise_records` and `belief_ratings` cascade from `thoughts`. `shared/delete_action.dart` holds `confirmDelete`, whose button reads Delete. See the `data-backup` spec.

## Goals / Non-Goals

**Goals:**
- Import data picks a file, validates it, asks with the Replace modal, then replaces everything atomically, with the messages in the mockup.

**Non-Goals:**
- No merge, no upgrade of old `formatVersion` files (there is only version 1), no repair of damaged files.

## Decisions

- **Parse and validate**: `decodeBackup(String text)` in `backup_codec.dart` returns a `DatabaseSnapshot` or throws `BackupFormatException(kind)` with kind `notLumi`, `newerVersion` or `damaged`. Order: JSON parse fails or is not an object, or `app != 'lumi'`, gives notLumi; `formatVersion` not an integer gives damaged and greater than `backupFormatVersion` gives newerVersion; then every required field and its type, `value` within 0 to 10, `priority` null or a `ThoughtPriority` name, unique thought ids, rating and record `thoughtId` present among the thoughts, and one record per (thoughtId, exercise), else damaged. Unknown exercise keys are kept. Rationale: everything is checked before the confirmation and before any write, so a bad file changes nothing (DB-014).
- **Messages**: notLumi reads "This is not a Lumi backup file", newerVersion "This backup was made by a newer version of Lumi", damaged "This backup file is damaged".
- **File service**: add `Future<PickedBackup?> pick()` returning file name and text, null when the dialog is closed. The default implementation opens a `.json` file with data loaded; the fake in tests returns a canned file.
- **Confirmation**: a new `confirmReplace(context, fileName, thoughtCount)` in `features/settings/widgets/` showing an `AlertDialog` titled "Replace everything?" with the file name, the count, one short paragraph saying current data is replaced and this cannot be undone, and Cancel and Replace, with no other advice. It is not `confirmDelete`, because the action is not a delete and its button must read Replace. It returns true only for Replace (DB-018, DB-019).
- **Replace**: `BackupDao.replaceAll(snapshot)` in one `transaction`: delete exercise records, ratings, then thoughts, then insert thoughts, ratings, records with their explicit ids. Any failure rolls the whole thing back (DB-024). SQLite's autoincrement counter moves past the largest inserted id by itself.
- **Controller**: `StorageActions.import()` runs pick, decode, confirm, replace and returns Imported n thoughts, the format message, or Could not import the backup. The confirm step needs a `BuildContext`, so the section passes a callback that shows the modal and returns bool. Live Drift streams refresh the lists and thought details with no extra code.
- **No deviation from ARCHITECTURE.md.**

## Risks / Trade-offs

- [A backup with ids clashing with the autoincrement counter] → Inserting explicit ids is allowed; the counter then continues above the maximum, so a later capture cannot collide.
- [Open screens hold ids that no longer exist after a replace] → The detail screen already closes for a missing thought (a covered existing behaviour); Settings is the open screen during import.
- [A very large file] → Parsed in memory; acceptable for one person's entries.
