# Proposal

## Why

Nothing exists yet but planning files. Every later change (thought capture, exercises, rescore) needs a project that runs on the user's phone and a place to put screens. Starting with only the smallest runnable app keeps this change reviewable and proves the stack before any domain work.

## What Changes

- Add an Expo (TypeScript) project with Expo Router, laid out as in `ARCHITECTURE.md`.
- Wire the local database (`expo-sqlite` + Drizzle) so it opens and migrates on app start, with no domain tables yet.
- Wire Jest, ESLint and Prettier, proven by one trivial passing test.
- Add the theme tokens (matte green) in `src/theme/`.
- Add a bottom bar with two tabs, Thoughts and Exercises, each showing an empty placeholder screen. The app opens on Thoughts.
- Runs in Expo Go on an Android phone only. No `.apk`, no EAS.
- Restructure files to match the updated `ARCHITECTURE.md`: feature subfolders (`components/`, `screens/`) and all non-E2E tests under `src/tests/`. No behavior change.

The `app-navigation` spec was drafted with this change and is open to the user's edits. The domain features (capturing a thought, running an exercise, rescoring) are **out of scope**.

## Capabilities

### New Capabilities
- `app-navigation`: how the user moves between the app's two top-level areas (Thoughts and Exercises) and which one opens first.

### Modified Capabilities

None.

## Tickets

| Ticket | Name | Depends on | Summary |
|---|---|---|---|
| T001 | project-setup | — | Runnable Expo project with Router, SQLite + Drizzle, Jest, lint/format, `src/` layout and theme tokens |
| T002 | navigation-shell | T001 | Bottom bar with Thoughts and Exercises tabs and placeholder screens; opens on Thoughts |
| T003 | align-structure | T002 | Move screens into feature `screens/` folders and tests into `src/tests/`, per the updated `ARCHITECTURE.md` |

## Impact

- **Code:** new project files at the repo root (`package.json`, config files) and `src/`.
- **Dependencies:** Expo, React Native, Expo Router, `expo-sqlite`, Drizzle ORM and `drizzle-kit`, Jest with `jest-expo`, React Native Testing Library, ESLint, Prettier, `@expo/vector-icons` (tab icons), and the peers Expo and npm require (`expo-asset`, `react-dom` pinned to match `react`).
- **Docs:** `ARCHITECTURE.md` gets a small update (the provisional green palette; `better-sqlite3` listed as deferred). `GLOSSARY.md` does not change: the tab names reuse the existing terms Thought and Exercise.
- **Out of scope:** `.apk` builds, EAS, iOS, dark theme, database tables, `better-sqlite3` data-layer test setup (comes with the first table), Maestro.
