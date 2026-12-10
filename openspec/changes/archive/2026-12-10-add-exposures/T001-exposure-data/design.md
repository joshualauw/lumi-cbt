---
status: done
depends_on: []
---

# Design

## Context

Drift on SQLite at schema version 8, step migrations generated from `drift_schemas/` snapshots. `belief_ratings` is the precedent for a table tied to a thought with `onDelete: cascade` (foreign keys are switched on in `beforeOpen`). `DiaryEntriesDao` shows the day-key style (`YYYY-MM-DD` text) and the `saveEntry` upsert; `parseDayKey` and `dayKey` already exist in `lib/features/diary/logic/diary_day.dart`. See proposal.md and the specs `exposures` and `exposure-history`.

## Goals / Non-Goals

**Goals:**
- An `exposures` table, its migration, a DAO, and the score bounds, so every later ticket builds on one data layer.

**Non-Goals:**
- No screens and no backup yet.

## Decisions

- **Table `exposures`**: `id` (autoincrement), `thought_id` (references `thoughts`, cascade delete), `day` (text `YYYY-MM-DD`), `score` (int 0 to 10), `note` (text, default empty), `created_at` and `updated_at` (epoch milliseconds). A unique index on `(thought_id, day)` makes "one exposure per thought per day" a constraint, not a convention (EX-024). A second index on `day` serves the Diary's per-day read.
- **Why not a column on `diary_entries`**: an exposure must exist on days with no diary entry (EX-006), and a day holds several, so it is its own table keyed by thought and day, not by diary entry.
- **Schema 9**: `from8To9` creates the table and both indexes. Run `make-migrations` for the snapshot and the generated steps, and commit the regenerated files, per ARCHITECTURE.md.
- **DAO `ExposuresDao`** (`lib/db/daos/`):
  - `watchDay(day)` streams that day's exposures joined with their thought's `situation` and `anxiousThought` (a small `ExposureOnDay` value: the row plus the two texts), ordered by `created_at` then `id` (EX-003, EX-037).
  - `watchForThought(thoughtId)` streams the thought's exposures, newest day first (EH-004).
  - `saveExposure({thoughtId, day, score, note, now})` runs in a transaction: updates score, note and `updated_at` of the row for that thought and day if there is one, keeping `created_at`, otherwise inserts (EX-024, EX-027). It throws `ArgumentError` for a score outside 0 to 10.
  - `deleteExposure(id)`.
  - `findForDay(thoughtId, day)` for the picker's "already faced" state.
- **Score bounds** live in `lib/features/exposures/logic/exposure_score.dart` (`exposureScoreMin = 0`, `exposureScoreMax = 10`, `formatScore(int)` returning "9/10" and `spokenScore(int)` returning "9 out of 10"), so the screens and the backup agree.
- **No deviation from ARCHITECTURE.md**, except that it needs an `exposures` feature folder and the Storage row would name the new table; that goes to `/architect` at archive only if the user asks.

## Risks / Trade-offs

- [A cascade delete removes exposures when a thought is deleted] → That is the specified behavior (EX-036); the thought's delete confirmation already says the thought is permanently removed.
- [The join reads thought text on every emission] → Tiny tables for one person; no caching is needed.
