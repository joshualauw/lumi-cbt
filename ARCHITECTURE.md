# Architecture

> Lumi is a personal, offline mobile app for capturing thoughts and working them through exercises. Domain: `GLOSSARY.md`. Behavior: specs (`openspec/`).

## Overview

| | |
|---|---|
| Product | Mobile app, single user, no backend |
| Platforms | Android for v1 (iOS later; same Expo codebase) |
| Stack | TypeScript, React Native with Expo |
| Constraints | Offline only, solo builder new to React Native, deadline next month, low-config choices preferred |

## Libraries

| Role | Library | Why |
|---|---|---|
| Framework | Expo (managed workflow) + React Native | Least setup; Expo Go for dev, EAS for builds |
| Language | TypeScript, strict | Types shared between schema, queries and UI |
| Navigation | Expo Router | File-based routes; Expo's default |
| Data / ORM | Drizzle ORM + `drizzle-kit` | User's choice; typed queries and migrations |
| Storage engine | `expo-sqlite` | User's choice (SQLite); runs in Expo Go |
| Validation | Zod | One schema library for form input |
| State | React built-ins + Drizzle live queries | Data lives in SQLite; no global store until needed |
| UI | React Native core + `StyleSheet` with a theme file | No component library for v1; fewer dependencies (`Decided by Claude`) |
| Testing | Jest + `jest-expo`, React Native Testing Library, in-memory `better-sqlite3` for data-layer tests | Agreed earlier |
| E2E | Maestro (not installed) | Agreed earlier; only on request or before a release |
| Tooling | npm, ESLint (`eslint-config-expo`), Prettier | Expo defaults; one package manager, one formatter (`Decided by Claude`) |

## Structure

```
lumi-cbt/
├── src/
│   ├── app/          # Expo Router routes only; no tests, no logic
│   ├── features/     # one folder per feature (thoughts, exercises, ...)
│   │   └── <feature>/
│   │       ├── components/   # UI pieces used by the feature's screens
│   │       ├── screens/      # screen components that routes render
│   │       ├── hooks/        # optional
│   │       └── data/         # optional; the feature's data access
│   ├── db/           # Drizzle schema, client, migrations
│   ├── shared/       # components and helpers used by 2+ features
│   ├── theme/        # colors, spacing, type tokens
│   └── tests/        # all non-E2E tests, mirroring the src/ layout
├── e2e/              # Maestro flows, one user journey each
├── openspec/         # specs and changes
├── GLOSSARY.md
└── ARCHITECTURE.md
```

| Rule | Decision |
|---|---|
| Organization | By feature, plus small `shared/` (`Decided by Claude`) |
| Feature folders | Every feature has `components/` and `screens/`; `hooks/` and `data/` only when needed. No loose files at a feature's top level |
| Folder size | Do not let one folder collect many files; nest into subfolders by purpose instead (numeric limit: see Open) |
| Tests | All non-E2E tests live in `src/tests/`, mirroring the source path (e.g. `src/tests/features/thoughts/screens/`), named `*.test.ts(x)`. Never under `src/app/` (Expo Router treats files there as routes). Specs are verified by unit or integration tests only, never E2E |
| Naming | Folders and files `kebab-case`; components `PascalCase`; names follow `GLOSSARY.md` terms |
| Package layout | Single package, no monorepo |

## Storage

| | |
|---|---|
| Engine | SQLite via `expo-sqlite` |
| Location | On-device only |
| Access | Drizzle ORM |
| Migrations | `drizzle-kit generate`; applied on app start with Drizzle's Expo SQLite migrator |
| Sensitive data | Personal mental-health entries. Stay on the phone, no network calls, no analytics. Encryption at rest: not decided (see Open) |
| Sync / backup | None. Export file for the therapist: Deferred |

## Deployment

| | |
|---|---|
| Target | Sideloaded Android `.apk`; no store release |
| Environments | Dev (Expo Go, later a dev build if needed) and one `preview` build |
| Build & release | EAS Build `preview` profile producing an `.apk` (`Decided by Claude`) |
| Versioning | Semantic version in `app.json`, bumped by hand per build |
| Monitoring | Deferred |

## UI

| | |
|---|---|
| Look & feel | Matte green, calm, not childish (`Decided by Claude` from the glossary's Why) |
| Color | Matte green primary, provisional (`#4F7355`; tokens in `src/theme/colors.ts`); light theme first, dark deferred |
| Type & spacing | System font, spacing scale in `src/theme/` |
| Components | Custom, built on React Native core |
| Accessibility | 48dp touch targets, 4.5:1 text contrast, labels on inputs and buttons |

## Open

| Item | Status | Needs |
|---|---|---|
| iOS support | Deferred | A reason to run on iPhone |
| Export to therapist (PDF or JSON) | Deferred | Therapist's preferred format; whether others view data |
| Database encryption and Android backup | Open | Decision on whether on-device plain SQLite is enough |
| Dark theme | Deferred | After v1 |
| E2E journey file format | Open | First journey to write |
| Max files per folder before nesting (suggest about 8) | TBD | User to confirm a number, or keep it as judgment |
| Meaning of a feature's `data/` folder (inferred: queries and mappers for that feature) | TBD | Confirm when the first feature needs it |
| Exact green palette | Open | Provisional values exist in `src/theme/colors.ts`; confirm in a design pass |
| `better-sqlite3` for data-layer tests | Deferred | Set up with the first database table (no tables yet) |

Not yet covered: error handling, privacy/security (encryption, backups, lock screen), CI/CD, observability.
