---
status: done
depends_on: []
---

# Design

## Context

See `proposal.md` for motivation and `specs/daily-basics/spec.md`, `specs/data-backup/spec.md`, and `specs/delete-everything/spec.md` for behavioral requirements.

Lumi stores all user data in SQLite via Drift (`AppDatabase`, currently `schemaVersion == 11`). Whole-database export, import, and delete-everything live in `BackupDao` (`lib/db/daos/backup_dao.dart`) and JSON serialization/validation in `lib/features/settings/logic/backup_codec.dart`. Diary entries (`DiaryEntries`) already use a unique `YYYY-MM-DD` local-date `day` column with epoch-millisecond `createdAt` and `updatedAt` timestamps.

## Goals / Non-Goals

**Goals:**
- Persist at most one daily basics log per local calendar day (`YYYY-MM-DD`) in a new `daily_basics` table (`schemaVersion` 11 -> 12).
- Provide typed pure-Dart enums/helpers for Movement (`none`, `light`, `active`), Eating (`bad`, `okay`, `good`), and Sleep hours (`1.0`..`12.0` in `0.5` steps).
- Expose reactive day-level queries and upsert/delete operations via `DailyBasicsDao` and Riverpod providers.
- Include `dailyBasics` in Backup JSON export/import with strict validation and backward compatibility for older backups.
- Clear `daily_basics` inside `BackupDao.deleteAll()` and update the Delete everything copy.

**Non-Goals:**
- No UI widgets, screens, or routes (handled in `T002-daily-basics-ui`).
- No month-level calendar badges for daily basics.

## Decisions

1. **Dedicated `daily_basics` table vs. columns on `diary_entries`**
   - **Decision:** Add a separate `DailyBasics` table with `id` (auto-increment PK), `day` (`TEXT UNIQUE`, `YYYY-MM-DD`), `sleepHours` (`REAL NULL`), `sleepNote` (`TEXT NOT NULL DEFAULT ''`), `movement` (`TEXT NULL`), `movementNote` (`TEXT NOT NULL DEFAULT ''`), `eating` (`TEXT NULL`), `eatingNote` (`TEXT NOT NULL DEFAULT ''`), `createdAt` (`INTEGER`), `updatedAt` (`INTEGER`).
   - **Rationale:** Daily basics can be logged, edited, and deleted independently of a diary entry (e.g. a day with sleep logged and no mood entry, or deleting a mood entry without deleting daily basics). Mirrors how `Exposures` is separate from `DiaryEntries`.
   - **Alternative considered:** Nullable columns on `diary_entries` — rejected because `diary_entries.mood` is required and deleting an entry would either orphan basics or couple both lifecycles.

2. **Sleep hours stored as `REAL` (`double?`) validated to `1.0..12.0` in `0.5` steps**
   - **Decision:** Store `sleepHours` as nullable `real()` in Drift and validate `(hours >= 1.0 && hours <= 12.0 && (hours * 2).roundToDouble() == hours * 2)` in DAO and backup codec.
   - **Rationale:** Clean, human-readable in JSON backups (`7.5`, `8.0`), exact in IEEE-754 binary floating point (every multiple of `0.5` is exact), and avoids unit conversion bugs.
   - **Alternative considered:** Integer half-hours (`2..24`) — less readable in backup JSON.

3. **Movement & Eating stored as nullable lowercase strings (`none`/`light`/`active`, `bad`/`okay`/`good`)**
   - **Decision:** Map `MovementLevel` and `EatingQuality` enums to stable lowercase strings in SQLite and JSON.
   - **Rationale:** Self-describing in backup JSON and resilient to enum reordering.

4. **Empty save deletes the row**
   - **Decision:** In `DailyBasicsDao.saveForDay`, if all three values are null and all three trimmed notes are empty, delete any existing row for `day` rather than storing an all-empty row.
   - **Rationale:** Guarantees the card never enters a "filled but everything is blank" state (satisfies `BA-016`).

5. **Backup compatibility (`formatVersion: 1`)**
   - **Decision:** Keep `formatVersion` at `1` and treat `dailyBasics` as an optional JSON list on import (defaulting to empty when absent), matching how `supplementItems`, `diaryEntries`, and `exposures` were added previously.
   - **Rationale:** Existing backups remain importable without a format bump.

6. **ARCHITECTURE.md alignment**
   - No deviations from `ARCHITECTURE.md`. Follows Drift migrations (`drift_dev make-migrations` + `drift_schemas/drift_schema_v12.json`), DAO placement in `lib/db/daos/`, pure-Dart logic in `lib/features/diary/logic/`, and Riverpod providers in `lib/features/diary/providers/`.

## Risks / Trade-offs

- **[Schema migration regression]** -> Generate step migration and schema snapshot with `drift_dev make-migrations` and add a `v11 -> v12` migration test in `test/drift/` confirming existing data survives untouched.
- **[Backup damage validation gaps]** -> Unit-test every invalid case (`sleepHours` out of range or non-0.5 step, unknown `movement`/`eating` values, invalid/duplicate `day`, duplicate `id`, mistyped fields, unknown extra fields).
