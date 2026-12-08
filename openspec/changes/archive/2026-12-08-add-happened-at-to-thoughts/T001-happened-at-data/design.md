---
status: done
depends_on: []
---

# Design

## Context

`Thoughts` has `created_at` and `updated_at` only, at schema version 3. `createdAt` is the save time, and on screen it does two jobs: the date on the card and the list order (`ORDER BY created_at DESC, id DESC`). The first belief rating is stamped with the same timestamp, but in its own table. `ThoughtsDao.createThought` takes an optional `now` that tests use to fix the time, and `updateThoughtText` writes only the two texts and `updated_at`. `ThoughtSummary` is also built by hand in a test. Behavior is in the `thought-capture`, `thought-list` and `exercise-thought-picker` deltas; motivation is in `proposal.md`.

## Goals / Non-Goals

**Goals:**
- A required `happened_at` on every thought, kept apart from `created_at`.
- A safe version 4 migration for thoughts that already exist.
- The DAO and the list order using it.

**Non-Goals:**
- No form field, no validation and no card change (T002).
- No change to belief ratings or to what `created_at` means.

## Decisions

- **Column.** `IntColumn get happenedAt => integer()()` on `Thoughts`, epoch milliseconds like its neighbours, with no database default, so a missing value fails to compile, not silently becomes 1970. Alternative: nullable column; rejected because every thought has a moment it happened, and null would push a fallback rule into every reader.
- **Migration, version 4.** `from3To4` uses Drift's `m.alterTable(TableMigration(...))` with `columnTransformer: {happenedAt: createdAt}` and `newColumns: [happenedAt]`. Drift rebuilds the table and fills the new column from the old one in the same statement, so a required column without a default works and every existing thought gets its saved time (the backfill). Alternative: `addColumn` with a default of 0 and a follow-up `UPDATE`; rejected because the default would stay in the schema and weaken the compile-time guard above.
- **Foreign keys during the rebuild.** `belief_ratings` and `exercise_records` reference `thoughts` with cascade delete. Drift turns foreign keys off while migrations run and checks them afterwards, so the rebuild must not delete child rows; a migration test with a thought, a rating and an exercise record proves it.
- **Snapshot.** `dart run drift_dev make-migrations` writes `drift_schema_v4.json` and the generated steps and test helpers; `from3To4` is wired by hand, as before.
- **DAO.** `ThoughtSummary` gains `happenedAt` (required). `createThought` takes an optional `happenedAt` that defaults to the same timestamp as `now`, so every existing caller and test keeps its meaning. `updateThoughtText` takes an optional `happenedAt`; when null it is left alone. Neither `created_at` nor any rating row is ever written by an edit. The summary query selects `t.happened_at`.
- **Order.** `ORDER BY t.happened_at DESC, t.created_at DESC, t.id DESC`. The same stream feeds the Thoughts list and the exercise picker, so the picker follows without its own change; its `orderForPicker` split keeps the incoming order.
- **No deviation** from `ARCHITECTURE.md`; it uses the migration approach it already names.

## Risks / Trade-offs

- [The table rebuild loses data or cascades deletes] → the migration test seeds a thought, a belief rating and an exercise record in a version 3 database and checks all three survive with `happenedAt` equal to `createdAt`.
- [`make-migrations` output differs from the last run] → generate it as its own task and compile the steps file and test helpers before relying on them.
- [A required `happenedAt` on `ThoughtSummary` breaks tests that build one by hand] → update `picker_order_test.dart`'s helper in this ticket; analyze finds every other place.
- [Two thoughts with the same happened time reshuffle] → ties fall back to the save time, then the id, which are stable.
