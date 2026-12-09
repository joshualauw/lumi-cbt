---
status: done
depends_on: []
---

# Design

## Context

Storage is Drift on SQLite, schema version 7, with step migrations generated from `drift_schemas/` snapshots (`make-migrations`). `supplement_items` is the nearest precedent for a table with no thought link, and `SupplementItemsDao` shows the DAO style (a `now` parameter for tests, streams for reads). See proposal.md and the specs `diary-entry` (one entry per day, local date, mood 0 to 5) and `diary-calendar`.

## Goals / Non-Goals

**Goals:**
- A `diary_entries` table, its migration, a DAO, and the pure helpers (mood scale, day keys, month grid) that every later ticket builds on.

**Non-Goals:**
- No screens, no nav item and no backup yet.

## Decisions

- **Table `diary_entries`**: `id` (autoincrement), `day` (text, unique), `mood` (int), `body` (text, default empty), `created_at` and `updated_at` (epoch milliseconds, like the other tables). The Dart getter is `body` because `text` would clash with Drift's `text()` column builder. The text is called "text" in the specs and the backup file; the backup codec maps it.
- **Day key**: `day` is the phone's local calendar date as `YYYY-MM-DD`, not a timestamp. That makes one-per-day a plain unique constraint, avoids time zone and midnight arithmetic (DN-023), and sorts and range-queries correctly as text. Alternative considered: midnight epoch milliseconds; rejected because daylight saving shifts break equality.
- **Schema 8**: `from7To8` creates the table. The unique index on `day` comes from the column's `unique()`. Run `make-migrations` so `drift_schemas/` gets the version 8 snapshot and the generated steps and migration test stay in sync, and commit the regenerated `*.g.dart`, per ARCHITECTURE.md.
- **DAO `DiaryEntriesDao`** (`lib/db/daos/`): `watchMonth(year, month)` streams the entries whose `day` falls between `YYYY-MM-01` and `YYYY-MM-31` (a text range, correct because the format is fixed width); `watchDay(day)` streams one entry or null; `saveEntry(day, mood, text, now)` runs in a transaction: if the day has a row it updates mood, text and `updated_at` and keeps `created_at`, otherwise it inserts (DN-021, DN-024); `deleteEntry(day)`. The DAO throws `ArgumentError` for a mood outside 0 to 5 so a bad value never reaches storage.
- **Pure helpers** in `lib/features/diary/logic/`:
  - `mood.dart`: `enum Mood` with `value` 0 to 5, `emoji` and `label`. Emoji 😞 🙁 😐 🙂 😊 😄 and labels Awful, Bad, Meh, Okay, Good, Great.
  - `diary_day.dart`: `dayKey(DateTime)`, `parseDayKey(String)` (null unless a real date, so 2026-02-30 fails), `formatDayLong` ("Wednesday 9 December 2026") and `formatDayShort` ("9 December 2026"), using fixed English name lists, since the app has no `intl` and its other dates are formatted by hand too.
  - `month_grid.dart`: from a year and month, the leading blank count with Monday as the first column, the day count (leap years included) and the weeks as rows of seven nullable days.
- **No deviation from ARCHITECTURE.md**, except that it needs a `diary` feature folder, and its Storage and UI rows gain the new table and area; that goes to `/architect` at archive (see proposal Impact).

## Risks / Trade-offs

- [A text day key can be malformed by a bad import] → The backup codec checks every day with `parseDayKey` (T005), and the DAO only ever writes keys from `dayKey`.
- [Fixed English month and weekday names] → Matches the app today (English only); a later localisation change would replace the two lists.
