# Tasks

## 1. Test database

- [x] 1.1 [feat] Install `better-sqlite3` and `@types/better-sqlite3` as dev dependencies; verify with `npm ls better-sqlite3` and a throwaway Jest test that opens `:memory:` and runs `SELECT 1` (if it fails to load on Node 24, stop and ask before continuing)

## 2. Schema and migration

- [x] 2.1 [feat] Add `thoughts` and `belief_ratings` to `src/db/schema.ts` (cascade delete, 0-10 check on `value`, index on `thought_id, created_at`); verify `npx tsc --noEmit` passes
- [x] 2.2 [feat] Run `npx drizzle-kit generate`; verify the new `0001_*.sql` creates both tables and `src/db/migrations/migrations.js` includes it
- [x] 2.3 [feat] Pass the schema to `drizzle(...)` in `src/db/client.ts` and run `PRAGMA foreign_keys = ON` after opening; verify `npx tsc --noEmit` and `npm run lint` pass

## 3. Database provider and test helper

- [x] 3.1 [feat] Add `DatabaseProvider`, `useDb()` and a change counter with `notifyChanged()` in `src/db/provider.tsx`, and wrap the app in `src/app/_layout.tsx` inside `MigrationGate`; verify `npm test` still passes and lint is clean
- [x] 3.2 [test] Add `src/tests/helpers/test-db.ts` that builds an in-memory `better-sqlite3` database with `src/db/migrations` applied; verify a smoke test finds both tables (covers none, helper only)

## 4. Data access

- [x] 4.1 [feat] Add `src/features/thoughts/data/thoughts-repository.ts` with create (thought plus first rating in one transaction), list (newest first, with current rating), get, update text and delete, each taking the database as its first argument; verify `npx tsc --noEmit` passes
- [x] 4.2 [test] Test the repository on the in-memory database: capture stores the thought and its first rating, the list is newest first with the latest rating as current, text edits keep the rating, delete removes the thought and all its ratings; verify the tests pass (covers TC-001, TC-008, TC-014, TL-002, TL-004)
