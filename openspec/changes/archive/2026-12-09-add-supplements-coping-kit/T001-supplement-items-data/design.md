---
status: done
depends_on: []
---

# Design

## Context

The database is Drift/SQLite, schema 6, with tables `thoughts`, `belief_ratings` and `exercise_records`; migrations are generated steps written by `dart run drift_dev make-migrations`, with a snapshot per version in `drift_schemas/default/` and generated test schemas in `test/drift/default/generated/`. `BackupDao` (`readAll`, `replaceAll`, `deleteAll`, one transaction each) works on a `DatabaseSnapshot` of the three tables; `backup_codec.dart` writes and reads the JSON backup (`formatVersion` 1) and reads only the keys it names. The Storage section's Delete everything tile and its confirmation say "thoughts, ratings and exercises". See proposal.md - Why, the specs `data-backup` and `delete-everything`, and the mockup frames "Delete everything modal" and "Settings".

## Goals / Non-Goals

**Goals:**
- A generic table for list-style supplements, a DAO for it, and backup, import and Delete everything that include it, with older backups still importing.

**Non-Goals:**
- No supplement UI yet, and no change to the backup format version.

## Decisions

- **Table**: `supplement_items` in `lib/db/tables/supplement_items.dart`: `id` autoincrement, `supplement` text (a key owned by the supplements feature, for example `coping_kit`), `title` text, `details` text with default empty string, `created_at` and `updated_at` integers (epoch milliseconds), and an index `supplement_items_supplement_idx` on `supplement`. No foreign key: a supplement item is not tied to a thought. Rationale: one plain row per item makes edit and delete trivial and serves the later "25 things" supplement too; alternative, one JSON record per supplement, rejected because every edit would rewrite a whole list.
- **Migration**: `schemaVersion` 7 and a `from6To7` step that creates the table and its index, then `make-migrations` writes the v7 snapshot and test schema. Existing rows are untouched. A migration test starts from a v6 database with data and checks it is kept and the table exists.
- **DAO**: `SupplementItemsDao` with `watchItems(supplement)` (ordered `created_at DESC, id DESC`), `addItem(supplement, title, details, now)`, `updateItem(id, title, details, now)` (changes only title, details and `updated_at`, so the place in the list is kept) and `deleteItem(id)`. The Drift class is `SupplementItem`.
- **Backup snapshot and wipe**: `DatabaseSnapshot` gets `supplementItems` (default empty), and `readAll`, `replaceAll` and `deleteAll` include the table in their one transaction (delete before insert, ids kept), so an import or a wipe is still all or nothing.
- **Codec**: `encodeBackup` writes a `supplementItems` list (`id`, `supplement`, `title`, `details`, `createdAt`, `updatedAt`). `decodeBackup` reads it as optional: absent means empty, present but not a list is damaged. A row needs `id`, `supplement`, `title`, `createdAt` and `updatedAt` of the right types and unique ids; `details` is optional and defaults to empty text; a supplement key the app does not know is kept. `formatVersion` stays 1. Rationale: this is the "added data is read as optional with a default" rule from the earlier backup change, now used for real.
- **Wording**: the Delete everything confirmation reads "All thoughts, ratings, exercises and coping methods will be deleted. This cannot be undone." and the tile reads "Delete all thoughts, ratings, exercises and coping methods". The import message still counts thoughts.
- **No deviation from ARCHITECTURE.md.** The new table and the other foundation updates are listed in the proposal for archive.

## Risks / Trade-offs

- [A generic table fits list supplements only] → A supplement of another shape adds its own table later; nothing here blocks that.
- [A backup with items for an unknown supplement] → It is kept and shown by nothing, so a future build can read it.
- [Existing tests assert the old wording] → Updated in this ticket (SE-004, DV-002).
