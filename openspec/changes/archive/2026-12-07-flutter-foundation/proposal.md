# Proposal

## Why

The user is moving Lumi from Expo/React Native to Flutter (`ARCHITECTURE.md` now describes the Flutter stack) because the exercises need a more interactive feel and Material 3 gives the cohesive look the current UI lacks. The app is at its smallest now (about 2,100 lines, one feature), so the move is cheapest before any exercise exists. This change lays the Flutter base that the thought features are ported onto in a later change.

## What Changes

- Remove the Expo/TypeScript app from the `experiment/flutter` branch (source, configs, Node tooling). It stays intact on `dev`, and a second checkout of `dev` next to this folder serves as the reference while porting.
- Create the Flutter project in place at the repo root as Dart package `lumi_cbt`, laid out as in `ARCHITECTURE.md` (`lib/app`, `lib/features`, `lib/db`, `lib/shared`, `lib/theme`, `test/`), with strict analysis and `flutter_lints`.
- Add the theme: a Material 3 `ColorScheme` seeded from `#3F6148`, plus spacing and type tokens in `lib/theme/`. Light theme only.
- Add the local database with Drift on SQLite: it opens and migrates on start with no domain tables yet, and is handed to screens through Riverpod. A schema snapshot for version 1 is recorded so later migrations are generated.
- Add the app shell: `go_router` with a Material 3 bottom bar of two destinations, Thoughts and Exercises. The app opens on Thoughts. Both areas show an empty placeholder for now.
- Turn off Android auto-backup (`android:allowBackup="false"`).
- Prove it with `flutter analyze` and `flutter test`, and a debug run on the user's Android device or emulator.

**Behavior is unchanged.** The existing `app-navigation` behavior (bottom bar with two areas, opens on Thoughts, placeholder areas) is rebuilt and the existing scenarios are the test targets. Thoughts shows a placeholder here only because capture, list and detail return in the next change. That temporary state is not a spec change. The change therefore declares `skip_specs: true`.

**Out of scope:** thought capture, list, detail and delete (next change, `flutter-thoughts`), exercises, rescore, release `.apk` and signing, Android application ID, launcher icon and splash, iOS, dark theme, Maestro, CI, database encryption and manual export/import backup.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

None. No spec-level behavior changes; see `skip_specs` in `.openspec.yaml`.

## Tickets

| Ticket | Name | Depends on | Summary |
|---|---|---|---|
| T001 | flutter-scaffold | — | Remove Expo app from the branch, create the Flutter project in place with the `ARCHITECTURE.md` layout, strict analysis, dependencies, `allowBackup=false`; runs on a device |
| T002 | theme-and-database | T001 | Material 3 theme from the `#3F6148` seed with spacing and type tokens; Drift database with zero tables, schema v1 snapshot, Riverpod provider, migration test |
| T003 | app-shell | T002 | `go_router` shell with a bottom bar (Thoughts, Exercises), placeholders, opens on Thoughts; widget tests for the `app-navigation` scenarios |

## Impact

- **Code:** the Expo app (`src/`, `package.json`, `package-lock.json`, `app.json`, `tsconfig.json`, `babel.config.js`, `metro.config.js`, `eslint.config.js`, `.prettierrc.json`, `drizzle.config.ts`) is removed from this branch. New: `pubspec.yaml`, `analysis_options.yaml`, `lib/`, `test/`, `android/`. `assets/images/` is left in place for later use as launcher and splash art. `.gitignore` is merged by hand: Node entries out, Flutter and Dart entries in.
- **Dependencies:** Flutter SDK (stable), `flutter_riverpod`, `go_router`, `drift`, `drift_flutter`, `drift_dev`, `build_runner`, `flutter_lints`.
- **Behavior:** none changes for the user. Until `flutter-thoughts` lands, the Thoughts area is a placeholder on this branch, which is expected for an experiment branch and never reaches `dev` in that state.
- **Docs:** `GLOSSARY.md` does not change; no new domain terms. `ARCHITECTURE.md` was already updated through `/architect` for this move; at archive it may need small edits only if a design Decision deviates from it (for example the Android application ID, listed as TBD there).
- **Git:** all work stays on `experiment/flutter`. Nothing is committed unless the user asks. The `dev` reference checkout uses `git worktree add`, which is run only with the user's go-ahead.
