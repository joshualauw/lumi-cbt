---
status: done
depends_on: [T004]
---

# Design

## Context

`DatabaseSnapshot` carries every table's rows, `BackupDao` reads, replaces and deletes them in one transaction each, and `backup_codec.dart` encodes and decodes with optional lists for later tables (`supplementItems`, `diaryEntries` are the precedents) and shared checks such as `parseDayKey`. The Delete everything modal text is in `settings_screen.dart` and the tile text in `storage_section.dart`. See proposal.md and the specs `data-backup`, `delete-everything` and `settings`.

## Goals / Non-Goals

**Goals:**
- Exposures survive Export and Import, older backups still import, bad exposures are rejected before anything changes, and Delete everything and the Settings tile cover them.

**Non-Goals:**
- No change to the backup `formatVersion` (stays 1).

## Decisions

- **Snapshot**: `DatabaseSnapshot` gets `exposures` (default empty so existing call sites compile). `readAll` reads it by id, `replaceAll` inserts it after the thoughts it points to, and `deleteAll` clears it before the thoughts, all inside the existing transactions (DB-024, DV-008).
- **Encode**: an `exposures` list of `{id, thoughtId, day, score, note, createdAt, updatedAt}`.
- **Decode, optional list**: absent or null means none (DB-044); `note` defaults to empty (DB-045). Checks, all throwing the "damaged" problem: id, thoughtId, day and score present with the right types, `day` a real date by `parseDayKey` (DB-048), `score` from 0 to 10 (DB-046, DB-050), `thoughtId` among the file's thoughts (DB-047), ids unique and `(thoughtId, day)` unique (DB-049). Other fields are ignored (DB-051).
- **Wording**: the modal reads "All thoughts, ratings, exercises, supplements, diary entries and exposures will be deleted. This cannot be undone." and the tile "Delete all thoughts, ratings, exercises, supplements, diary entries and exposures".
- **Round-trip check**: a widget test exports, deletes everything, imports, then checks the Diary card and the thought detail section show the exposures again (DB-042, DV-013).
- **ARCHITECTURE.md**: its Sync / backup row would gain the optional `exposures` list; raised at archive only if the user asks.

## Risks / Trade-offs

- [A backup made by this version imported into an older app] → The older app ignores the unknown list and imports without exposures; acceptable, the version stays 1 on purpose.
