---
status: done
depends_on: [T004]
---

# Design

## Context

`DatabaseSnapshot` carries every table's rows; `BackupDao` reads, replaces and deletes them in one transaction each; `backup_codec.dart` encodes to and decodes from JSON, with optional lists for tables added later (`supplementItems` is the precedent). The Delete everything modal text lives in `settings_screen.dart` and the tile text in `storage_section.dart`. See proposal.md and the specs `data-backup`, `delete-everything` and `settings`.

## Goals / Non-Goals

**Goals:**
- Diary entries survive Export and Import, older backups still import, bad entries are rejected before anything changes, and Delete everything and the Settings tile cover the Diary.

**Non-Goals:**
- No change to the backup `formatVersion` (stays 1) and no change to the import count message, which still counts thoughts.

## Decisions

- **Snapshot**: `DatabaseSnapshot` gets `diaryEntries` (default empty list, so existing call sites compile). `readAll` reads it ordered by id, `replaceAll` inserts it, `deleteAll` clears it, all inside the existing transactions (DB-024, DV-008).
- **Encode**: a `diaryEntries` list of `{id, day, mood, text, createdAt, updatedAt}`; `text` maps to the `body` column.
- **Decode, optional list**: absent or null means none (DB-035); `text` defaults to empty (DB-036). Checks, all throwing the "damaged" problem: id and `day` present with expected types, `day` a real date by `parseDayKey` (DB-038), `mood` an int from 0 to 5 (DB-037, DB-040), ids unique and days unique (DB-039). Other fields are ignored (DB-041).
- **Wording**: the modal reads "All thoughts, ratings, exercises, supplements and diary entries will be deleted. This cannot be undone." and the tile "Delete all thoughts, ratings, exercises, supplements and diary entries".
- **Dependency note**: the codec in `features/settings` imports `parseDayKey` from `features/diary/logic`, so the backup checks days with the same rule the diary writes them with. It is the only cross-feature import of this change.
- **Round-trip check**: a widget test exports, deletes everything, imports, then opens Diary and sees the entries (DB-033, DV-012).
- **No deviation from ARCHITECTURE.md**: its Sync / backup row gains the optional `diaryEntries` list; for `/architect` at archive.

## Risks / Trade-offs

- [A backup made by this version imported into an older app] → The older app ignores unknown lists, so it imports without the diary; acceptable, and the version stays 1 on purpose.
