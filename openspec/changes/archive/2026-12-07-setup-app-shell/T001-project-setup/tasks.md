# Tasks

T001 is tooling; it adds no spec behavior, so it has no scenario codes. Its one test only proves the test setup works.

## 1. Scaffold the project

- [x] 1.1 [feat] Generate the default TypeScript + Expo Router template in a scratch folder, copy it into the repo root without overwriting docs, `openspec/`, `.claude/`, `.agents/` or `.gitignore` (merge `.gitignore` lines by hand), and delete the template's demo screens; verify `package.json` exists and `git status` shows no changes to existing files
- [x] 1.2 [feat] Move routes to `src/app/` and create `src/features/`, `src/db/`, `src/shared/`, `src/theme/` with `.gitkeep`; verify the tree matches `ARCHITECTURE.md` and Expo Router still finds routes
- [x] 1.3 [feat] Start the dev server with `npx expo start`; verify it starts and bundles without errors (opening it in Expo Go is the user's own manual test)

## 2. Lint, format and tests

- [x] 2.1 [feat] Add ESLint (`eslint-config-expo`) and Prettier with `lint` and `format` scripts; verify `npm run lint` passes
- [x] 2.2 [feat] Add Jest with `jest-expo` and React Native Testing Library, and a `test` script; verify the runner starts
- [x] 2.3 [test] Add one trivial passing test (first in `src/shared/`, moved to `src/tests/` by T003; never under `src/app/`); verify `npm test` passes

## 3. Database

- [x] 3.1 [feat] Install `expo-sqlite`, `drizzle-orm`, `drizzle-kit`; add the Drizzle config, empty schema and database client in `src/db/` (database `lumi.db`); verify `npx tsc --noEmit` passes
- [x] 3.2 [feat] Add Metro `.sql` source extension and the inline-import Babel plugin for migrations; verify the app still bundles
- [x] 3.3 [feat] Generate the baseline migration with `drizzle-kit generate --custom` (plain generate emits nothing without tables) and give it a no-op `SELECT 1;` statement, since SQLite rejects a comment-only statement; verify the migration file and its journal exist in `src/db/` and the SQL runs as a prepared statement
- [x] 3.4 [feat] Run the migrator at app start and block rendering until it finishes or fails; verify `npx expo export --platform android` bundles without errors and `npx tsc --noEmit` passes (running it in Expo Go is the user's own manual test)

## 4. Theme and docs

- [x] 4.1 [feat] Add `src/theme/` with matte green color, spacing and type tokens (light only, provisional palette); verify a token import compiles and `npm run lint` passes
- [x] 4.2 [docs] Update `ARCHITECTURE.md`: record the provisional palette in the UI section and add `better-sqlite3` to deferred items until the first table; re-read the changed sections to verify
