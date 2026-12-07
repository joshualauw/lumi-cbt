---
status: done
depends_on: []
---

# Design

## Context

`src/db/schema.ts` is empty, `src/db/client.ts` opens `lumi.db` with no schema, and the only migration is a no-op baseline. This ticket adds the first tables and the data access every later ticket uses. Behavior is in the `thought-capture` and `thought-list` specs; motivation is in `proposal.md`.

## Goals / Non-Goals

**Goals:**
- `thoughts` and `belief_ratings` tables with a migration.
- Data access for create, list, get, edit text and delete, covering the rules in TC-001, TC-008, TC-014, TL-002 and TL-004.
- A way for screens and tests to receive the database, and for lists to refresh after a change.
- Data-layer tests on an in-memory SQLite (first use of `better-sqlite3`).

**Non-Goals:**
- No screens, forms or validation (T002, T003).
- No Rescore API; a second rating is only inserted directly in tests.

## Decisions

- **Tables.** `thoughts`: `id` (integer, auto-increment key), `situation`, `anxious_thought` (text, required), `created_at`, `updated_at` (integer, epoch milliseconds). `belief_ratings`: `id`, `thought_id` (required, references `thoughts.id`, `ON DELETE CASCADE`), `value` (integer with a 0-10 check), `created_at`; index on (`thought_id`, `created_at`). Alternative: a rating column on `thoughts`; rejected so Rescore later is just a new row.
- **Current rating** is the `belief_ratings` row with the latest `created_at` for the thought (highest `id` breaks ties).
- **Data access** lives in `src/features/thoughts/data/` and takes the database as its first argument, typed as a synchronous Drizzle SQLite database. The same code runs on `expo-sqlite` in the app and `better-sqlite3` in tests. Capture inserts the thought and its first rating in one transaction.
- **Database access in the app** goes through a small `DatabaseProvider` and `useDb()` in `src/db/`, so tests can supply their own database instead of mocking the native module. The provider also keeps a change counter; mutations call `notifyChanged()` and list/detail hooks re-read when it changes.
- **Deviation from ARCHITECTURE.md (State row):** it names "Drizzle live queries". Live queries only run on the `expo-sqlite` driver, so they cannot run in `better-sqlite3` tests. A change counter plus plain repository reads works on both and stays simple. Archive should update that row.
- **Foreign keys** are switched on in `client.ts` with `PRAGMA foreign_keys = ON`; a test deletes a thought and checks its ratings are gone.
- **Migration** is generated with `drizzle-kit generate` as `0001_*.sql`; the bundled `migrations.js` is regenerated with it. The baseline stays.
- **Test setup:** `src/tests/helpers/test-db.ts` creates an in-memory `better-sqlite3` database and applies `src/db/migrations` with Drizzle's `better-sqlite3` migrator. Tests live in `src/tests/features/thoughts/data/`.
- **A feature's `data/` folder** is defined here as that feature's database queries and mappers. This settles the Open row in ARCHITECTURE.md; archive should update it.

## Risks / Trade-offs

- [`better-sqlite3` is a native module and may not install or load on Node 24 under the Jest preset] → install and run one trivial test first; if it fails, stop and pick another test database before writing more.
- [Foreign keys left off would orphan ratings] → pragma in `client.ts` plus a test.
- [Change counter refreshes every list after any change] → fine at this data size.
