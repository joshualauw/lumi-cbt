---
status: done
depends_on: [T002]
---

# Design

## Context

Drift schema 5 has `thoughts.happened_at integer NOT NULL`, added by the v3 to v4 step. Migrations are generated steps (`app_database.steps.dart`) written by `dart run drift_dev make-migrations`, with snapshots in `drift_schemas/default/` and generated test schemas in `test/drift/default/generated/`; `app_database_migration_test.dart` verifies each step. After T002 nothing writes `happened_at` except one line in `createThought`, and nothing reads it except `ThoughtSummary`, `_summarySql` and `backup_codec.dart`. The backup file writes `happenedAt` and `decodeBackup` requires it (`formatVersion` 1). See the specs `data-backup` (DB-025, DB-026).

## Goals / Non-Goals

**Goals:**
- Schema 6 without `happened_at`, every other value kept, and a backup that no longer carries it but still reads older files.

**Non-Goals:**
- No new backup format version, no export of the dropped values.

## Decisions

- **Migration**: bump `schemaVersion` to 6 and add `from5To6: (m, schema) => m.dropColumn(schema.thoughts, 'happened_at')`, then run `dart run drift_dev make-migrations` to write the v6 snapshot, the steps file and the test schemas. Rationale: SQLite 3.35 and later drops a column in place, and `drift_flutter` bundles a recent SQLite. Alternative if the test or device SQLite is older: `m.alterTable(TableMigration(schema.thoughts))`, which rebuilds the table without the column (the v3 to v4 step already uses `alterTable`).
- **Data loss**: dropping the column is permanent. Thoughts whose user-chosen moment differed from the saved time keep only the saved time. The proposal recommends exporting a backup first; older backups still hold the old values but they are no longer read.
- **Table, DAO and summary**: remove `happenedAt` from the `Thoughts` table and its comment, from `ThoughtSummary`, from `_summarySql` and `_toSummary`, and delete the temporary `happenedAt: timestamp` line in `createThought`. Regenerate `app_database.g.dart` with `build_runner`.
- **Backup codec**: `encodeBackup` stops writing `happenedAt`; `decodeBackup` stops reading it and builds `Thought` without it. Because the decoder reads only the keys it names, an old file with `happenedAt`, or any other extra key, imports unchanged (DB-025, DB-026). `formatVersion` stays 1 and `backupFormatVersion` does not change. Alternative: bump to 2, rejected because the change is backward compatible in both directions.
- **Policy for later columns (not built)**: a column added in future is read as optional with a default when absent, so older backups still import; `formatVersion` changes only for a breaking change. Removals need nothing, as shown here. This is a note for whoever adds the next column, not a requirement of this change.
- **No deviation from ARCHITECTURE.md**: it already requires generated step migrations with snapshots.

## Risks / Trade-offs

- [The migration cannot be undone on a real phone] → The proposal tells the user to export first; the migration test proves rows keep their text, priority, created time and ratings.
- [`dropColumn` fails on an old SQLite] → The migration test runs it; the `alterTable` fallback above is ready.
- [Test helpers and sample backups still carry `happenedAt`] → They are updated in this ticket; one old-format sample is kept on purpose for DB-026.
